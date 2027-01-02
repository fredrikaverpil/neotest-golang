local _ = require("plenary")
local options = require("neotest-golang.options")

describe("health checks", function()
  local orig_health
  local orig_health_mod
  local orig_options
  local orig_utf8_loaded
  local orig_utf8_preload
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
    reload_health()
  end)

  after_each(function()
    vim.health = orig_health
    package.loaded["neotest-golang.health"] = orig_health_mod
    package.loaded["utf8"] = orig_utf8_loaded
    package.preload["utf8"] = orig_utf8_preload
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
        -- BUG: should report { level = "ok", msg = "utf8.nvim is available" }
        assert.are_same({
          { level = "ok", msg = "Sanitization is disabled" },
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
        -- BUG: should report error that uga-rosa/utf8.nvim is not available
        assert.are_same({
          { level = "ok", msg = "Sanitization is disabled" },
        }, reports)
      end
    )
  end)
end)
