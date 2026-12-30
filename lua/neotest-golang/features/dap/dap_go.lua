--- DAP (dap-go) setup related functions.

local logger = require("neotest-golang.lib.logging")
local options = require("neotest-golang.options")

local M = {}

---@return table
local function resolve_dap_go_opts()
  local dap_go_opts = options.get().dap_go_opts or {}
  if type(dap_go_opts) == "function" then
    dap_go_opts = dap_go_opts()
  end
  if type(dap_go_opts) ~= "table" then
    logger.error(
      "dap_go_opts must be, or return, a table; got: " .. type(dap_go_opts)
    )
  end
  return vim.deepcopy(dap_go_opts)
end

---@param dap_go_opts table
local function setup_dap_go(dap_go_opts)
  local dap = require("dap")
  local existing_configs = dap.configurations and dap.configurations.go
  if existing_configs ~= nil then
    dap.configurations.go = nil
  end
  local ok, err = pcall(require("dap-go").setup, dap_go_opts)
  if existing_configs ~= nil then
    dap.configurations.go = existing_configs
  end
  if not ok then
    error(err, 0)
  end
end

---No-op: get_dap_config prepares nvim-dap-go and returns the launch config.
---@param _ string
function M.setup_debugging(_) end

---Configure nvim-dap-go for the test package directory and return the DAP
---launch configuration (with an `after` hook to reset nvim-dap-go).
--- @param test_path string
--- @param test_name_regex string?
--- @return table
function M.get_dap_config(test_path, test_name_regex)
  local dap_go_opts_original = resolve_dap_go_opts()
  local dap_go_opts = vim.deepcopy(dap_go_opts_original)
  if dap_go_opts.delve == nil then
    dap_go_opts.delve = {}
  end
  dap_go_opts.delve.cwd = test_path
  logger.debug({ "Provided dap_go_opts for DAP: ", dap_go_opts })
  setup_dap_go(dap_go_opts)

  -- :help dap-configuration
  local dap_config = {
    type = "go",
    name = "Neotest-golang",
    request = "launch",
    mode = "test",
    program = test_path,
    outputMode = "remote",
    -- Neotest's DAP strategy strips `after` and passes it to dap.run().
    after = function()
      logger.debug({
        "Resetting provided dap_go_opts for DAP: ",
        dap_go_opts_original,
      })
      setup_dap_go(dap_go_opts_original)
    end,
  }

  if test_name_regex ~= nil then
    dap_config.args = { "-test.run", test_name_regex }
  end

  if dap_go_opts.delve ~= nil and dap_go_opts.delve.build_flags ~= nil then
    dap_config.buildFlags = dap_go_opts.delve.build_flags
  end

  return dap_config
end

function M.assert_dap_prerequisites()
  local dap_go_found = pcall(require, "dap-go")
  if not dap_go_found then
    local msg = "You must have leoluz/nvim-dap-go installed to use DAP strategy. "
      .. "See the neotest-golang README for more information."
    logger.error(msg)
    error(msg)
  end
end

return M
