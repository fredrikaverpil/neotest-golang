--- This is the main entry point for the neotest-golang adapter. It follows the
--- Neotest interface: https://github.com/nvim-neotest/neotest/blob/master/lua/neotest/adapters/interface.lua

local lib = require("neotest-golang.lib")
local logger = require("neotest-golang.lib.logging")
local options = require("neotest-golang.options")
local query = require("neotest-golang.query")
local results_finalize = require("neotest-golang.results_finalize")
local runspec = require("neotest-golang.runspec")

local M = {}

--- See neotest.Adapter for the full interface.
--- @class Adapter : neotest.Adapter
--- @field name string
M.Adapter = {
  name = "neotest-golang",
  init = function() end,
}

--- Whether the Go toolchain is available. Without it, no tests can be
--- executed, so the adapter disables itself. Reported by
--- :checkhealth neotest-golang.
--- @return boolean
local function go_available()
  return vim.fn.executable("go") == 1
end

--- Find root path for test suite.
--- @async
--- @param dir string @Directory to treat as cwd
--- @return string | nil @Absolute root dir of test suite
function M.Adapter.root(dir)
  if not go_available() then
    logger.debug("Binary 'go' not found on PATH, disabling adapter")
    return nil
  end
  return lib.find.root_for_tests(dir)
end

--- Filter directories when searching for test files
--- @async
--- @param name string Name of directory
--- @param rel_path string Path to directory, relative to root
--- @param root string Root directory of project
--- @return boolean
function M.Adapter.filter_dir(name, rel_path, root)
  -- Check filter_dirs (simple name matching)
  local ignore_dirs = M.Adapter.options.filter_dirs
  if type(ignore_dirs) == "function" then
    ignore_dirs = ignore_dirs()
  end

  for _, ignore in ipairs(ignore_dirs) do
    if name == ignore then
      return false
    end
  end

  -- Check filter_dir_patterns (glob pattern matching)
  local patterns = M.Adapter.options.filter_dir_patterns
  if type(patterns) == "function" then
    patterns = patterns()
  end

  if patterns and #patterns > 0 then
    for _, pattern in ipairs(patterns) do
      local path_to_match
      if lib.path.is_absolute_pattern(pattern) then
        -- For absolute patterns, construct full path
        if rel_path == "." then
          path_to_match = root .. "/" .. name
        else
          path_to_match = root .. "/" .. rel_path .. "/" .. name
        end
      else
        -- For relative patterns, use rel_path + name
        if rel_path == "." then
          path_to_match = name
        else
          path_to_match = rel_path .. "/" .. name
        end
      end

      if lib.path.matches_glob_pattern(path_to_match, pattern) then
        return false
      end
    end
  end

  return true
end

--- @async
--- @param file_path string
--- @return boolean
function M.Adapter.is_test_file(file_path)
  if not vim.endswith(file_path, "_test.go") then
    return false
  end
  if not go_available() then
    return false
  end
  return not lib.goenv.should_skip(file_path, vim.uv.cwd())
end

--- Given a file path, parse all the tests within it.
--- @async
--- @param file_path string Absolute file path
--- @return neotest.Tree | nil
function M.Adapter.discover_positions(file_path)
  return query.detect_tests(file_path)
end

--- Build the runspec, which describes what command(s) are to be executed.
--- @param args neotest.RunArgs
--- @return neotest.RunSpec | neotest.RunSpec[] | nil
function M.Adapter.build_spec(args)
  -- Set extra args so that they can be past to the "go test" command later down the line.
  lib.extra_args.set(args.extra_args)

  --- The tree object, describing the AST-detected tests and their positions.
  --- @type neotest.Tree
  local tree = args.tree

  if not tree then
    logger.error("Unexpectedly did not receive a neotest.Tree.")
    return
  end

  --- The position object, describing the current directory, file or test.
  --- @type neotest.Position
  local pos = tree:data() -- NOTE: causes <file> is not accessible by the current user!

  -- Below is the main logic of figuring out how to execute tests. In short,
  -- a "runspec" is defined for each command to execute.
  -- Neotest also distinguishes between different "position types":
  -- - "dir": A directory of tests
  -- - "file": A single test file
  -- - "namespace": A set of tests, collected under the same namespace
  -- - "test": A single test
  --
  -- If a valid runspec is built and returned from this function, it will be
  -- executed by Neotest. But if, for some reason, this function returns nil,
  -- Neotest will call this function again, but using the next position type
  -- (in this order: dir, file, namespace, test). This gives the ability to
  -- have fallbacks.
  -- For example, if a runspec cannot be built for a file of tests, we can
  -- instead try to build a runspec for each individual test file. The end
  -- result would in this case produce multiple commands to execute (for each
  -- test) rather than one command for the file.
  -- The idea here is not to have such fallbacks take place in the future, but
  -- while this adapter is being developed, it can be useful to have such
  -- functionality.

  if pos.type == "dir" and pos.path == vim.fn.getcwd() then
    -- A runspec is to be created, based on running all tests in the given
    -- directory. In this case, the directory is also the current working
    -- directory.
    return runspec.dir.build(pos, tree, args.strategy)
  elseif pos.type == "dir" then
    -- A runspec is to be created, based on running all tests in the given
    -- directory. In this case, the directory is a sub-directory of the current
    -- working directory.
    return runspec.dir.build(pos, tree, args.strategy)
  elseif pos.type == "file" then
    -- A runspec is to be created, based on on running all tests in the given
    -- file.
    return runspec.file.build(pos, tree, args.strategy)
  elseif pos.type == "namespace" then
    logger.error("Namespace positions are not supported", true)
    return nil
  elseif pos.type == "test" then
    -- A runspec is to be created, based on on running the given test.
    return runspec.test.build(pos, tree, args.strategy)
  end

  logger.error(
    "Unknown Neotest position type, "
      .. "cannot build runspec with position type: "
      .. pos.type
  )
end

--- Process the test command output and result. Populate test outcome into the
--- Neotest internal tree structure.
--- @async
--- @param spec neotest.RunSpec
--- @param result neotest.StrategyResult
--- @param tree neotest.Tree
--- @return table<string, neotest.Result> | nil
function M.Adapter.results(spec, result, tree)
  local pos = tree:data()

  if pos.type == "dir" then
    -- A test command executed a directory of tests and the output/status must
    -- now be processed.
    local results = results_finalize.test_results(spec, result, tree)
    if not spec.context.is_dap_active then
      M.workaround_neotest_issue_391(result)
    end
    return results
  elseif pos.type == "file" then
    -- A test command executed a file of tests and the output/status must
    -- now be processed.
    local results = results_finalize.test_results(spec, result, tree)
    if not spec.context.is_dap_active then
      M.workaround_neotest_issue_391(result)
    end
    return results
  elseif pos.type == "namespace" then
    logger.error("Namespace positions are not supported", true)
    return {}
  elseif pos.type == "test" then
    -- A test command executed a single test and the output/status must now be
    -- processed.
    local results = results_finalize.test_results(spec, result, tree)
    if not spec.context.is_dap_active then
      M.workaround_neotest_issue_391(result)
    end
    return results
  end

  logger.error(
    "Cannot process test results due to unknown Neotest position type:"
      .. pos.type
  )
end

--- Workaround, to avoid JSON in output panel, erase contents of output.
--- @async
--- @param result neotest.StrategyResult
function M.workaround_neotest_issue_391(result)
  -- FIXME: once output is processed, erase file contents, so to avoid JSON in
  -- output panel. This is a workaround for now, only because of
  -- https://github.com/nvim-neotest/neotest/issues/391

  if result.output ~= nil then
    lib.file.write_lines_async(result.output, {})
  end
end

--- Adapter options.
setmetatable(M.Adapter, {
  __call = function(_, opts)
    options.setup(opts)
    M.Adapter.options = options.get()
    logger.debug(
      "Adapter loaded with options: " .. vim.inspect(M.Adapter.options)
    )
    return M.Adapter
  end,
})

return M.Adapter
