--- DAP (dap-go) setup related functions.

local logger = require("neotest-golang.lib.logging")
local options = require("neotest-golang.options")

local M = {}

local user_adapter
local applied_adapter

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
  local existing_configs = dap.configurations.go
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

---Return the DAP launch configuration for the test package directory, with
---`before`/`after` hooks that manage `dap.adapters.go` via nvim-dap-go.
--- @param test_path string
--- @param test_name_regex string?
--- @return table
function M.get_dap_config(test_path, test_name_regex)
  local dap_go_opts = resolve_dap_go_opts()
  local has_custom_opts = not vim.tbl_isempty(dap_go_opts)

  -- :help dap-configuration
  local dap_config = {
    type = "go",
    name = "Neotest-golang",
    request = "launch",
    mode = "test",
    program = test_path,
    dlvCwd = test_path,
    outputMode = "remote",
    -- Neotest's DAP strategy strips `before` and `after` and passes them to dap.run().
    before = function()
      local dap = require("dap")
      local owned = dap.adapters.go ~= nil
        and dap.adapters.go == applied_adapter
      if not owned then
        user_adapter = dap.adapters.go
      end
      if has_custom_opts or owned or user_adapter == nil then
        logger.debug({ "Provided dap_go_opts for DAP: ", dap_go_opts })
        local ok, err = pcall(setup_dap_go, dap_go_opts)
        if not ok then
          dap.adapters.go = user_adapter
          error(err, 0)
        end
        applied_adapter = dap.adapters.go
      end
    end,
    after = function()
      local dap = require("dap")
      if user_adapter ~= nil and dap.adapters.go == applied_adapter then
        dap.adapters.go = user_adapter
      end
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
