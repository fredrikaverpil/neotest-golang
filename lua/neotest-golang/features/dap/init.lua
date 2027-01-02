--- DAP setup related functions.

local logger = require("neotest-golang.lib.logging")
local options = require("neotest-golang.options")

---@class DapConfig
---@field type string DAP adapter type (e.g., "go")
---@field name? string DAP session name
---@field request string DAP request type (e.g., "launch", "attach")
---@field mode? string DAP mode (e.g., "test", "debug")
---@field program string Path to program to debug
---@field cwd? string Working directory for the debuggee
---@field dlvCwd? string Working directory for Delve
---@field outputMode? string Delve output mode (e.g., "remote")
---@field stdoutTo? string Redirect debuggee stdout
---@field stderrTo? string Redirect debuggee stderr
---@field args? string[] Optional arguments to pass to the program
---@field buildFlags? string|string[] Optional Go build flags for Delve
---@field env? table<string, string> Optional environment variables
---@field before? fun(): table? Hook executed before dap.run
---@field after? fun() Hook executed after the DAP session finishes

local M = {}

local PENDING_RUN_TIMEOUT_MS = 5000

local pending_run = nil
local pending_timer = nil

local function stop_pending_timer()
  if pending_timer ~= nil then
    pending_timer:stop()
    if not pending_timer:is_closing() then
      pending_timer:close()
    end
    pending_timer = nil
  end
end

local function clear_pending(token)
  if pending_run ~= token then
    return
  end
  pending_run = nil
  stop_pending_timer()
end

local function assert_dap_installed()
  local dap_ok = pcall(require, "dap")
  if not dap_ok then
    logger.error(
      "You must have mfussenegger/nvim-dap installed to use DAP strategy."
    )
  end
end

local function assert_no_active_session()
  if pending_run ~= nil then
    logger.error(
      "A debug run is already starting; wait for it or try again in a few seconds."
    )
  end
  local dap = require("dap")
  if type(dap.session) == "function" and dap.session() ~= nil then
    logger.error(
      "A debug session is already active; stop it before starting another."
    )
  end
end

--- Get the DAP implementation based on configured mode
--- @return table DAP implementation module
local function get_dap_implementation()
  local dap_impl
  local selected_dap_mode = options.get().dap_mode
  if type(selected_dap_mode) == "function" then
    selected_dap_mode = selected_dap_mode()
  end

  if selected_dap_mode == "dap-go" then
    dap_impl = require("neotest-golang.features.dap.dap_go")
  elseif selected_dap_mode == "manual" then
    dap_impl = require("neotest-golang.features.dap.dap_manual")
  else
    local msg = "Got dap-mode: `"
      .. tostring(selected_dap_mode)
      .. "` that cannot be used. "
      .. "See the neotest-golang README for more information."
    logger.error(msg)
  end

  return dap_impl
end

--- Get DAP configuration for debugging tests
--- @param test_path string Directory path containing tests
--- @param test_name_regex string|nil Optional regex to match specific tests
--- @return DapConfig DAP configuration table
function M.get_dap_config(test_path, test_name_regex)
  local dap_impl = get_dap_implementation()
  assert_dap_installed()
  assert_no_active_session()
  local dap_config = dap_impl.get_dap_config(test_path, test_name_regex)
  if type(dap_config.name) ~= "string" or dap_config.name == "" then
    dap_config.name = "Neotest-golang"
  end
  return dap_config
end

--- Guard against concurrent launches (e.g. Neotest's `debug_marked`) before
--- `nvim-dap` has initialized `dap.session()`.
--- @param dap_config DapConfig
--- @param timeout_ms? integer Fallback timeout before auto-clearing if never started
function M.mark_run_pending(dap_config, timeout_ms)
  assert_no_active_session()
  local token = {}

  local timer = vim.uv.new_timer()
  if timer == nil then
    logger.warn("Could not allocate fallback timer for DAP pending-run guard.")
    return
  end
  timer:unref()
  local started, start_err = timer:start(
    timeout_ms or PENDING_RUN_TIMEOUT_MS,
    0,
    vim.schedule_wrap(function()
      clear_pending(token)
    end)
  )
  if not started then
    if not timer:is_closing() then
      timer:close()
    end
    logger.warn(
      "Could not start fallback timer for DAP pending-run guard: "
        .. tostring(start_err)
    )
    return
  end

  pending_run = token
  pending_timer = timer

  local orig_before = dap_config.before
  dap_config.before = function(...)
    if orig_before then
      local ok, res = pcall(orig_before, ...)
      if not ok then
        clear_pending(token)
        error(res, 0)
      end
      return res
    end
  end

  local orig_after = dap_config.after
  dap_config.after = function(...)
    clear_pending(token)
    if orig_after then
      return orig_after(...)
    end
  end
end

--- Clear any pending-run state.
function M.reset_pending_run()
  pending_run = nil
  stop_pending_timer()
end

return M
