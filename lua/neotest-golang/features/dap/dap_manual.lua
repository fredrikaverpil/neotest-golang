--- DAP (manual dap configuration) setup related functions.

local logger = require("neotest-golang.lib.logging")
local options = require("neotest-golang.options")

local M = {}

---Deep-copy a config table and materialize table-backed __index chains so
---inherited fields survive Neotest's vim.tbl_extend and are never mutated.
---@param config table
---@return table
local function copy_config(config)
  local copy = vim.deepcopy(config)
  local visited = { [config] = true }
  local mt = getmetatable(config)
  local materialized = false
  while type(mt) == "table" and type(mt.__index) == "table" do
    local index = mt.__index
    if visited[index] then
      break
    end
    visited[index] = true
    materialized = true
    for k, v in pairs(index) do
      if rawget(copy, k) == nil then
        copy[k] = vim.deepcopy(v)
      end
    end
    mt = getmetatable(index)
  end
  if materialized then
    setmetatable(copy, nil)
  end
  return copy
end

---Manual configurations need no global debugger setup.
---@param cwd string
function M.setup_debugging(cwd) end

---This will setup a dap configuration to run tests
---@param test_path string
---@param test_name_regex string?
---@return table
function M.get_dap_config(test_path, test_name_regex)
  local dap_manual_config = options.get().dap_manual_config
  if type(dap_manual_config) == "function" then
    dap_manual_config = dap_manual_config()
  end

  if type(dap_manual_config) ~= "table" then
    logger.error(
      "dap_manual_config must be, or return, a table; got: "
        .. type(dap_manual_config)
    )
  end

  dap_manual_config = copy_config(dap_manual_config)

  if
    type(dap_manual_config.type) ~= "string" or dap_manual_config.type == ""
  then
    logger.error("dap_manual_config.type must be a non-empty string")
  end

  if
    type(dap_manual_config.request) ~= "string"
    or dap_manual_config.request == ""
  then
    logger.error("dap_manual_config.request must be a non-empty string")
  end

  local dap_ok, dap = pcall(require, "dap")
  if not dap_ok then
    logger.error(
      "You must have mfussenegger/nvim-dap installed to use DAP strategy."
    )
  end

  if type(dap_manual_config.before) ~= "function" then
    local adapter = type(dap.adapters) == "table"
        and dap.adapters[dap_manual_config.type]
      or nil
    if type(adapter) ~= "table" and type(adapter) ~= "function" then
      logger.error(
        "No valid DAP adapter configured for dap_manual_config.type `"
          .. dap_manual_config.type
          .. "` in require('dap').adapters."
      )
    end
  end

  if dap_manual_config.request == "launch" then
    dap_manual_config.mode = dap_manual_config.mode or "test"
  end
  if
    dap_manual_config.outputMode == nil
    and dap_manual_config.stdoutTo == nil
    and dap_manual_config.stderrTo == nil
  then
    dap_manual_config.outputMode = "remote"
  end

  dap_manual_config.program = test_path
  dap_manual_config.cwd = dap_manual_config.cwd or test_path
  dap_manual_config.dlvCwd = dap_manual_config.dlvCwd or test_path

  local orig_args = dap_manual_config.args
  if
    orig_args ~= nil
    and type(orig_args) ~= "table"
    and type(orig_args) ~= "function"
  then
    logger.error(
      "dap_manual_config.args must be a table or function; got: "
        .. type(orig_args)
    )
  end

  if test_name_regex ~= nil then
    if type(orig_args) == "function" then
      dap_manual_config.args = function(...)
        local resolved = orig_args(...)
        if resolved == nil then
          return { "-test.run", test_name_regex }
        end
        if dap.ABORT ~= nil and resolved == dap.ABORT then
          logger.error(
            "dap_manual_config.args returned dap.ABORT, which is not supported under Neotest."
          )
        end
        if type(resolved) ~= "table" then
          logger.error(
            "dap_manual_config.args function must return a table or nil; got: "
              .. type(resolved)
          )
        end
        local args_copy = vim.deepcopy(resolved)
        vim.list_extend(args_copy, { "-test.run", test_name_regex })
        return args_copy
      end
    elseif type(orig_args) == "table" then
      local args_copy = vim.deepcopy(orig_args)
      vim.list_extend(args_copy, { "-test.run", test_name_regex })
      dap_manual_config.args = args_copy
    else
      dap_manual_config.args = { "-test.run", test_name_regex }
    end
  end
  return dap_manual_config
end

---Dummy function is needed to be corresponding to dap-go setup (just like trait implementation)
function M.assert_dap_prerequisites() end

return M
