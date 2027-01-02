local _ = require("plenary")
local options = require("neotest-golang.options")
local path = require("neotest-golang.lib.path")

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
  local orig_ts_loaded
  local orig_ts_preload
  local orig_os_uname
  local orig_is_cgo_enabled
  local orig_get_runtime_file
  local reports
  local health
  local cgo = require("neotest-golang.lib.cgo")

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
    orig_ts_loaded = package.loaded["nvim-treesitter"]
    orig_ts_preload = package.preload["nvim-treesitter"]
    orig_os_uname = vim.uv.os_uname
    orig_is_cgo_enabled = cgo.is_cgo_enabled
    orig_get_runtime_file = vim.api.nvim_get_runtime_file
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
    package.loaded["nvim-treesitter"] = orig_ts_loaded
    package.preload["nvim-treesitter"] = orig_ts_preload
    vim.uv.os_uname = orig_os_uname
    cgo.is_cgo_enabled = orig_is_cgo_enabled
    vim.api.nvim_get_runtime_file = orig_get_runtime_file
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

  describe("dap_status", function()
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

    local function run_dap_status()
      health.binary_found_on_path = function() end
      health.dap_status()
      return reports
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
        local dap_reports = run_dap_status()

        -- Assert
        assert.are_same({
          { level = "ok", msg = "dap is available" },
          { level = "info", msg = "dapui is not available (optional)" },
          { level = "ok", msg = "dap_mode is 'dap-go'" },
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
        local dap_reports = run_dap_status()

        -- Assert
        assert.are_same({
          { level = "ok", msg = "dap is available" },
          { level = "ok", msg = "dapui is available" },
          { level = "ok", msg = "dap_mode is 'dap-go'" },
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
      local dap_reports = run_dap_status()

      -- Assert
      assert.are_same({
        { level = "ok", msg = "dap is available" },
        { level = "info", msg = "dapui is not available (optional)" },
        { level = "ok", msg = "dap_mode is 'manual'" },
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
        local dap_reports = run_dap_status()

        -- Assert
        assert.are_same({
          { level = "ok", msg = "dap is available" },
          { level = "info", msg = "dapui is not available (optional)" },
          { level = "ok", msg = "dap_mode is 'manual'" },
          {
            level = "error",
            msg = "dap_manual_config is empty (must define at least 'type' and 'request')",
          },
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
        local dap_reports = run_dap_status()

        -- Assert
        assert.are_equal(0, called)
        assert.are_same({
          { level = "ok", msg = "dap is available" },
          { level = "info", msg = "dapui is not available (optional)" },
          { level = "ok", msg = "dap_mode is 'manual'" },
          {
            level = "info",
            msg = "dap_manual_config is a function (validated at debug time)",
          },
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
      local dap_reports = run_dap_status()

      -- Assert
      assert.are_same({
        { level = "ok", msg = "dap is available" },
        { level = "info", msg = "dapui is not available (optional)" },
        { level = "ok", msg = "dap_mode is 'manual'" },
      }, dap_reports)
    end)

    it("reports an error for an invalid dap_mode", function()
      -- Arrange
      options.setup({ dap_mode = "invalid" })
      set_module_available("dap", true)
      set_module_available("dapui", false)
      set_module_available("dap-go", false)

      -- Act
      local dap_reports = run_dap_status()

      -- Assert
      assert.are_same({
        { level = "ok", msg = "dap is available" },
        { level = "info", msg = "dapui is not available (optional)" },
        {
          level = "error",
          msg = "Invalid dap_mode: 'invalid' (expected 'dap-go' or 'manual')",
        },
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
      local dap_reports = run_dap_status()

      -- Assert
      assert.are_same({
        { level = "ok", msg = "dap is available" },
        { level = "info", msg = "dapui is not available (optional)" },
        { level = "error", msg = "dap_mode function failed: boom" },
      }, dap_reports)
    end)
  end)

  describe("race_detection_enabled_without_cgo_enabled", function()
    before_each(function()
      vim.uv.os_uname = function()
        return { sysname = "Linux" }
      end
    end)

    it(
      "errors when table go_test_args has -race and CGO is disabled",
      function()
        -- Arrange
        options.setup({ go_test_args = { "-v", "-race" } })
        cgo.is_cgo_enabled = function()
          return false
        end

        -- Act
        health.race_detection_enabled_without_cgo_enabled()

        -- Assert
        assert.are_same({
          {
            level = "error",
            msg = "CGO_ENABLED is disabled but -race is part of go_test_args.",
          },
        }, reports)
      end
    )

    it(
      "resolves function-form go_test_args and errors when -race is present with CGO disabled",
      function()
        -- Arrange
        options.setup({
          go_test_args = function()
            return { "-v", "-race" }
          end,
        })
        cgo.is_cgo_enabled = function()
          return false
        end

        -- Act
        health.race_detection_enabled_without_cgo_enabled()

        -- Assert
        assert.are_same({
          {
            level = "error",
            msg = "CGO_ENABLED is disabled but -race is part of go_test_args.",
          },
        }, reports)
      end
    )

    it(
      "resolves function-form go_test_args without error when -race is absent",
      function()
        -- Arrange
        options.setup({
          go_test_args = function()
            return { "-v", "-count=1" }
          end,
        })
        cgo.is_cgo_enabled = function()
          return false
        end

        -- Act
        health.race_detection_enabled_without_cgo_enabled()

        -- Assert
        assert.are_same({}, reports)
      end
    )

    it("reports an error when function-form go_test_args throws", function()
      -- Arrange
      options.setup({
        go_test_args = function()
          error("boom", 0)
        end,
      })

      -- Act
      health.race_detection_enabled_without_cgo_enabled()

      -- Assert
      assert.are_same({
        { level = "error", msg = "go_test_args function failed: boom" },
      }, reports)
    end)
  end)

  describe("nvim_treesitter_branch_check", function()
    local tmp_dirs

    local function make_ts_dir(files)
      local root = path.normalize_path(vim.fn.tempname())
      table.insert(tmp_dirs, root)
      local lua_dir = root .. "/lua/nvim-treesitter"
      vim.fn.mkdir(lua_dir, "p")
      vim.fn.writefile({ "return {}" }, lua_dir .. "/init.lua")
      for _, filename in ipairs(files) do
        vim.fn.writefile({ "return {}" }, lua_dir .. "/" .. filename)
      end
      return root
    end

    before_each(function()
      tmp_dirs = {}
      package.loaded["nvim-treesitter"] = {}
      package.preload["nvim-treesitter"] = nil
    end)

    after_each(function()
      for _, dir in ipairs(tmp_dirs) do
        vim.fn.delete(dir, "rf")
      end
    end)

    it("does nothing when nvim-treesitter is not available", function()
      -- Arrange
      package.loaded["nvim-treesitter"] = nil
      package.preload["nvim-treesitter"] = function()
        error("module 'nvim-treesitter' not found")
      end

      -- Act
      health.nvim_treesitter_branch_check()

      -- Assert
      assert.are_same({}, reports)
    end)

    it("detects main branch from runtimepath", function()
      -- Arrange
      local ts_root = make_ts_dir({ "config.lua" })
      vim.api.nvim_get_runtime_file = function(name, _)
        if name == "lua/nvim-treesitter/init.lua" then
          return { ts_root .. "/lua/nvim-treesitter/init.lua" }
        end
        return {}
      end

      -- Act
      health.nvim_treesitter_branch_check()

      -- Assert
      assert.are_same({
        { level = "info", msg = "Found " .. ts_root .. " (main)" },
        {
          level = "ok",
          msg = "nvim-treesitter appears to be on 'main' branch (recommended for neotest-golang v2+)",
        },
      }, reports)
    end)

    it("detects master branch from runtimepath and reports error", function()
      -- Arrange
      local ts_root = make_ts_dir({ "configs.lua" })
      vim.api.nvim_get_runtime_file = function(name, _)
        if name == "lua/nvim-treesitter/init.lua" then
          return { ts_root .. "/lua/nvim-treesitter/init.lua" }
        end
        return {}
      end

      -- Act
      health.nvim_treesitter_branch_check()

      -- Assert
      assert.are_same({
        { level = "info", msg = "Found " .. ts_root .. " (master)" },
        {
          level = "error",
          msg = "nvim-treesitter appears to be on 'master' branch (neotest-golang v2+ requires 'main' branch)",
        },
      }, reports)
    end)

    it(
      "warns when both main and master indicators exist in the same install",
      function()
        -- Arrange
        local ts_root = make_ts_dir({ "config.lua", "configs.lua" })
        vim.api.nvim_get_runtime_file = function(name, _)
          if name == "lua/nvim-treesitter/init.lua" then
            return { ts_root .. "/lua/nvim-treesitter/init.lua" }
          end
          return {}
        end

        -- Act
        health.nvim_treesitter_branch_check()

        -- Assert
        assert.are_same({
          { level = "info", msg = "Found " .. ts_root .. " (main)" },
          { level = "info", msg = "Found " .. ts_root .. " (master)" },
          {
            level = "warn",
            msg = "nvim-treesitter branch detection inconclusive (found indicators for both branches)",
          },
        }, reports)
      end
    )

    it(
      "reports info when nvim-treesitter init.lua is not on runtimepath",
      function()
        -- Arrange
        vim.api.nvim_get_runtime_file = function()
          return {}
        end

        -- Act
        health.nvim_treesitter_branch_check()

        -- Assert
        assert.are_same({
          {
            level = "info",
            msg = "Could not locate nvim-treesitter installation path",
          },
        }, reports)
      end
    )
  end)
end)
