--- DAP (manual dap configuration) setup related functions.

local logger = require("neotest-golang.lib.logging")
local options = require("neotest-golang.options")

local M = {}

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

  dap_manual_config = vim.deepcopy(dap_manual_config)
  dap_manual_config.program = test_path
  dap_manual_config.cwd = dap_manual_config.cwd or test_path
  dap_manual_config.dlvCwd = dap_manual_config.dlvCwd or test_path

  if test_name_regex ~= nil then
    dap_manual_config.args = dap_manual_config.args or {}
    vim.list_extend(dap_manual_config.args, { "-test.run", test_name_regex })
  end
  return dap_manual_config
end

---Dummy function is needed to be corresponding to dap-go setup (just like trait implementation)
function M.assert_dap_prerequisites() end

return M
