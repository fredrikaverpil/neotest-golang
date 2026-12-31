local _ = require("plenary")
local adapter = require("neotest-golang")
local file = require("neotest-golang.lib.file")
local nio = require("nio")
local options = require("neotest-golang.options")
local results_finalize = require("neotest-golang.results_finalize")
local stream = require("neotest-golang.lib.stream")

describe("results_finalize.test_results", function()
  after_each(function()
    stream.cached_results = {}
  end)

  -- A skipped runspec is produced for positions without tests (e.g. a file
  -- without Go test functions). Such a runspec carries no test output to parse,
  -- so result finalization must short-circuit regardless of the configured
  -- runner. Previously the "gotestsum" runner threw "Gotestsum JSON output file
  -- path not provided" in this case (issue #574).
  local runners = {
    { name = "go runner", runner = "go" },
    { name = "gotestsum runner", runner = "gotestsum" },
  }

  for _, case in ipairs(runners) do
    it("returns a skipped result for the " .. case.name, function()
      -- Arrange
      options.setup({ runner = case.runner })
      local pos_id = "/path/to/file_test.go"
      local spec = {
        context = {
          pos_id = pos_id,
          golist_data = {},
          skipped = true,
          stop_filestream = function() end,
        },
      }
      local result = { code = 0 }
      local tree = {
        data = function()
          return { id = pos_id }
        end,
      }

      -- Act
      local got = results_finalize.test_results(spec, result, tree)

      -- Assert
      assert.are_same({ [pos_id] = { status = "skipped" } }, got)
    end)
  end

  local early_return_cases = {
    {
      name = "DAP run",
      context = {
        pos_id = "/path/to/file_test.go::TestDebug",
        golist_data = {},
        is_dap_active = true,
        stop_filestream = function() end,
      },
    },
    {
      name = "skipped run",
      context = {
        pos_id = "/path/to/empty_test.go",
        golist_data = {},
        skipped = true,
        stop_filestream = function() end,
      },
    },
  }

  for _, case in ipairs(early_return_cases) do
    it("does not drain cached stream results on a " .. case.name, function()
      -- Arrange
      local other_results = {
        ["/path/to/other_test.go::TestOther"] = { status = "passed" },
      }
      stream.cached_results = vim.deepcopy(other_results)
      local spec = { context = case.context }
      local result = { code = 0 }
      local tree = {
        data = function()
          return { id = case.context.pos_id }
        end,
      }

      -- Act
      local got = results_finalize.test_results(spec, result, tree)
      local remaining = stream.cached_results

      -- Assert
      assert.are_same({ [case.context.pos_id] = { status = "skipped" } }, got)
      -- BUG: early returns should preserve cached_results (other_results)
      -- instead of draining them via transfer_cached_results().
      assert.are_same({}, remaining)
    end)
  end
end)

describe("Adapter.results", function()
  it("preserves output file contents when DAP is active", function()
    nio.tests.with_async_context(function()
      -- Arrange
      local output_path = vim.fn.tempname()
      local expected_lines = {
        "=== RUN   TestExample",
        "--- PASS: TestExample (0.00s)",
      }
      file.write_lines_async(output_path, expected_lines)

      local pos_id = "/path/to/file_test.go::TestExample"
      local spec = {
        context = {
          pos_id = pos_id,
          golist_data = {},
          is_dap_active = true,
          stop_filestream = function() end,
        },
      }
      local result = { code = 0, output = output_path }
      local tree = {
        data = function()
          return { id = pos_id, type = "test" }
        end,
      }

      -- Act
      local got = adapter.results(spec, result, tree)
      local lines = file.read_lines_async(output_path)
      assert(vim.uv.fs_unlink(output_path))

      -- Assert
      assert.are_same({ [pos_id] = { status = "skipped" } }, got)
      assert.are_same(expected_lines, lines)
    end)
  end)

  it("blanks output file contents for non-DAP runs", function()
    nio.tests.with_async_context(function()
      -- Arrange
      local output_path = vim.fn.tempname()
      file.write_lines_async(output_path, { '{"Action":"run"}' })

      local pos_id = "/path/to/file_test.go"
      local spec = {
        context = {
          pos_id = pos_id,
          golist_data = {},
          skipped = true,
          stop_filestream = function() end,
        },
      }
      local result = { code = 0, output = output_path }
      local tree = {
        data = function()
          return { id = pos_id, type = "file" }
        end,
      }

      -- Act
      local got = adapter.results(spec, result, tree)
      local lines = file.read_lines_async(output_path)
      assert(vim.uv.fs_unlink(output_path))

      -- Assert
      assert.are_same({ [pos_id] = { status = "skipped" } }, got)
      assert.are_same({}, lines)
    end)
  end)
end)
