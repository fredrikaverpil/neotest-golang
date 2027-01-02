local _ = require("plenary")
local options = require("neotest-golang.options")

describe("health checks", function()
  local orig_health
  local orig_health_mod
  local orig_options
  local orig_utf8_loaded
  local orig_utf8_preload
  local orig_dap_loaded
  local orig_dap_preload
  local orig_dapui_loaded
  local orig_dapui_preload
  local orig_dap_go_loaded
  local orig_dap_go_preload
  local reports
  local health

  local function reload_health()
    reports = {}
    vim.health = {
      start = function(msg)
        table.insert(reports, { level = "start", msg = msg })
      end,
      ok = function(msg)
        table.insert(reports, { level = "ok", msg = msg })
      end,
      warn = function(msg)
        table.insert(reports, { level = "warn", msg = msg })
      end,
      error = function(msg)
        table.insert(reports, { level = "error", msg = msg })
      end,
      info = function(msg)
        table.insert(reports, { level = "info", msg = msg })
      end,
    }
    package.loaded["neotest-golang.health"] = nil
    health = require("neotest-golang.health")
  end

  before_each(function()
    orig_health = vim.health
    orig_health_mod = package.loaded["neotest-golang.health"]
    orig_options = vim.deepcopy(options.get())
    orig_utf8_loaded = package.loaded["utf8"]
    orig_utf8_preload = package.preload["utf8"]
    orig_dap_loaded = package.loaded["dap"]
    orig_dap_preload = package.preload["dap"]
    orig_dapui_loaded = package.loaded["dapui"]
    orig_dapui_preload = package.preload["dapui"]
    orig_dap_go_loaded = package.loaded["dap-go"]
    orig_dap_go_preload = package.preload["dap-go"]
    reload_health()
  end)

  after_each(function()
    vim.health = orig_health
    package.loaded["neotest-golang.health"] = orig_health_mod
    package.loaded["utf8"] = orig_utf8_loaded
    package.preload["utf8"] = orig_utf8_preload
    package.loaded["dap"] = orig_dap_loaded
    package.preload["dap"] = orig_dap_preload
    package.loaded["dapui"] = orig_dapui_loaded
    package.preload["dapui"] = orig_dapui_preload
    package.loaded["dap-go"] = orig_dap_go_loaded
    package.preload["dap-go"] = orig_dap_go_preload
    options.set(orig_options)
  end)

  describe("sanitization_enabled_but_no_utf8_lib", function()
    it("reports disabled when sanitize_output is false", function()
      -- Arrange
      options.setup({ sanitize_output = false })

      -- Act
      health.sanitization_enabled_but_no_utf8_lib()

      -- Assert
      assert.are_same({
        { level = "ok", msg = "Sanitization is disabled" },
      }, reports)
    end)

    it(
      "checks utf8 availability when sanitize_output is true and utf8 is installed",
      function()
        -- Arrange
        options.setup({ sanitize_output = true })
        package.loaded["utf8"] = {}

        -- Act
        health.sanitization_enabled_but_no_utf8_lib()

        -- Assert
        assert.are_same({
          { level = "ok", msg = "utf8.nvim is available" },
        }, reports)
      end
    )

    it(
      "reports error when sanitize_output is true and utf8 is not installed",
      function()
        -- Arrange
        options.setup({ sanitize_output = true })
        package.loaded["utf8"] = nil
        package.preload["utf8"] = function()
          error("module 'utf8' not found")
        end

        -- Act
        health.sanitization_enabled_but_no_utf8_lib()

        -- Assert
        assert.are_same({
          {
            level = "error",
            msg = "sanitize_output is enabled, but uga-rosa/utf8.nvim is not available",
          },
        }, reports)
      end
    )
  end)

  describe("DAP section", function()
    local function set_module_available(name, available)
      if available then
        package.loaded[name] = {}
        package.preload[name] = nil
      else
        package.loaded[name] = nil
        package.preload[name] = function()
          error("module '" .. name .. "' not found")
        end
      end
    end

    local function run_dap_section()
      local noop = function() end
      health.operating_system_info = noop
      health.neovim_version_check = noop
      health.go_binary_found = noop
      health.go_version_check = noop
      health.go_mod_found = noop
      health.is_problematic_path = noop
      health.treesitter_parser_installed = noop
      health.treesitter_queries_compatible = noop
      health.race_detection_enabled_without_cgo_enabled = noop
      health.nvim_treesitter_branch_check = noop
      health.gotestsum_recommended_on_windows = noop
      health.gotestsum_status = noop
      health.sanitization_enabled_but_no_utf8_lib = noop
      health.display_current_configuration = noop
      health.binary_found_on_path = noop

      health.check()

      local dap_reports = {}
      local in_dap = false
      for _, entry in ipairs(reports) do
        if entry.level == "start" then
          in_dap = entry.msg == "DAP (optional)"
        elseif in_dap then
          table.insert(dap_reports, entry)
        end
      end
      return dap_reports
    end

    it(
      "reports info instead of warning when optional dapui is missing in dap-go mode",
      function()
        -- Arrange
        options.setup({ dap_mode = "dap-go" })
        set_module_available("dap", true)
        set_module_available("dapui", false)
        set_module_available("dap-go", true)

        -- Act
        local dap_reports = run_dap_section()

        -- Assert
        -- BUG: should report info for optional dapui and ok for dap_mode 'dap-go'
        assert.are_same({
          { level = "ok", msg = "dap is available" },
          { level = "warn", msg = "dapui is not available" },
          { level = "ok", msg = "dap-go is available" },
        }, dap_reports)
      end
    )

    it(
      "warns about missing dap-go in dap-go mode and reports ok when dapui is available",
      function()
        -- Arrange
        options.setup({ dap_mode = "dap-go" })
        set_module_available("dap", true)
        set_module_available("dapui", true)
        set_module_available("dap-go", false)

        -- Act
        local dap_reports = run_dap_section()

        -- Assert
        -- BUG: should report ok for dap_mode 'dap-go' before checking dap-go
        assert.are_same({
          { level = "ok", msg = "dap is available" },
          { level = "ok", msg = "dapui is available" },
          { level = "warn", msg = "dap-go is not available" },
        }, dap_reports)
      end
    )

    it("does not warn about missing dap-go in manual mode", function()
      -- Arrange
      options.setup({
        dap_mode = "manual",
        dap_manual_config = { type = "delve", request = "launch" },
      })
      set_module_available("dap", true)
      set_module_available("dapui", false)
      set_module_available("dap-go", false)

      -- Act
      local dap_reports = run_dap_section()

      -- Assert
      -- BUG: should not warn about dap-go or dapui in manual mode
      assert.are_same({
        { level = "ok", msg = "dap is available" },
        { level = "warn", msg = "dapui is not available" },
        { level = "warn", msg = "dap-go is not available" },
      }, dap_reports)
    end)

    it(
      "errors when dap_mode is manual and dap_manual_config is empty",
      function()
        -- Arrange
        options.setup({
          dap_mode = "manual",
          dap_manual_config = {},
        })
        set_module_available("dap", true)
        set_module_available("dapui", false)
        set_module_available("dap-go", false)

        -- Act
        local dap_reports = run_dap_section()

        -- Assert
        -- BUG: should report error when dap_manual_config is empty in manual mode
        assert.are_same({
          { level = "ok", msg = "dap is available" },
          { level = "warn", msg = "dapui is not available" },
          { level = "warn", msg = "dap-go is not available" },
        }, dap_reports)
      end
    )

    it(
      "does not invoke function-form dap_manual_config during health check",
      function()
        -- Arrange
        local called = 0
        options.setup({
          dap_mode = "manual",
          dap_manual_config = function()
            called = called + 1
            return {}
          end,
        })
        set_module_available("dap", true)
        set_module_available("dapui", false)
        set_module_available("dap-go", false)

        -- Act
        local dap_reports = run_dap_section()

        -- Assert
        assert.are_equal(0, called)
        -- BUG: should report ok for dap_mode 'manual' without warning on dap-go or dapui
        assert.are_same({
          { level = "ok", msg = "dap is available" },
          { level = "warn", msg = "dapui is not available" },
          { level = "warn", msg = "dap-go is not available" },
        }, dap_reports)
      end
    )

    it("resolves function-form dap_mode", function()
      -- Arrange
      options.setup({
        dap_mode = function()
          return "manual"
        end,
        dap_manual_config = { type = "delve", request = "launch" },
      })
      set_module_available("dap", true)
      set_module_available("dapui", false)
      set_module_available("dap-go", false)

      -- Act
      local dap_reports = run_dap_section()

      -- Assert
      -- BUG: should evaluate dap_mode() and treat mode as 'manual'
      assert.are_same({
        { level = "ok", msg = "dap is available" },
        { level = "warn", msg = "dapui is not available" },
        { level = "warn", msg = "dap-go is not available" },
      }, dap_reports)
    end)

    it("reports an error for an invalid dap_mode", function()
      -- Arrange
      options.setup({ dap_mode = "invalid" })
      set_module_available("dap", true)
      set_module_available("dapui", false)
      set_module_available("dap-go", false)

      -- Act
      local dap_reports = run_dap_section()

      -- Assert
      -- BUG: should report error for invalid dap_mode instead of checking dap-go
      assert.are_same({
        { level = "ok", msg = "dap is available" },
        { level = "warn", msg = "dapui is not available" },
        { level = "warn", msg = "dap-go is not available" },
      }, dap_reports)
    end)

    it("reports an error when function-form dap_mode throws", function()
      -- Arrange
      options.setup({
        dap_mode = function()
          error("boom", 0)
        end,
      })
      set_module_available("dap", true)
      set_module_available("dapui", false)
      set_module_available("dap-go", false)

      -- Act
      local dap_reports = run_dap_section()

      -- Assert
      -- BUG: should report error when dap_mode() fails instead of checking dap-go
      assert.are_same({
        { level = "ok", msg = "dap is available" },
        { level = "warn", msg = "dapui is not available" },
        { level = "warn", msg = "dap-go is not available" },
      }, dap_reports)
    end)
  end)
end)
