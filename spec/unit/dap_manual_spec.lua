local dap = require("neotest-golang.features.dap")
local options = require("neotest-golang.options")

describe("manual DAP configuration", function()
  local orig_dap
  local fake_dap

  before_each(function()
    orig_dap = package.loaded["dap"]
    fake_dap = {
      ABORT = {},
      adapters = {
        go = function() end,
      },
    }
    package.loaded["dap"] = fake_dap
  end)

  after_each(function()
    package.loaded["dap"] = orig_dap
    options.set({ dap_mode = "dap-go", dap_manual_config = {} })
  end)

  it(
    "uses a fresh table for each run without mutating the user configuration",
    function()
      local config = { type = "go", args = { "-test.v" } }
      options.setup({ dap_mode = "manual", dap_manual_config = config })
      local a = dap.get_dap_config("/one", "^TestA$")
      dap.setup_debugging("/one")
      local b = dap.get_dap_config("/two", "^TestB$")
      dap.setup_debugging("/two")
      local all = dap.get_dap_config("/three", nil)
      dap.setup_debugging("/three")
      assert.are.same({ "-test.v", "-test.run", "^TestA$" }, a.args)
      assert.are.same({ "-test.v", "-test.run", "^TestB$" }, b.args)
      assert.are.same({ "-test.v" }, all.args)
      assert.are.same({ type = "go", args = { "-test.v" } }, config)
      assert.are.equal("/one", a.cwd)
      assert.are.equal("/two", b.cwd)
      assert.are.equal("/three", all.cwd)
    end
  )

  it("sets cwd and program on a function-provided configuration", function()
    local config = { type = "go", args = { "-test.v" } }
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        return config
      end,
    })
    local result = dap.get_dap_config("/package", "^TestA$")
    dap.setup_debugging("/package")
    assert.are.equal("/package", result.cwd)
    assert.are.equal("/package", result.program)
    assert.are.same({ "-test.v", "-test.run", "^TestA$" }, result.args)
    assert.are.same({ type = "go", args = { "-test.v" } }, config)
  end)

  it("calls the configuration function only once per run", function()
    local calls = 0
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        calls = calls + 1
        return { type = "go" }
      end,
    })
    local result = dap.get_dap_config("/package", nil)
    dap.setup_debugging("/package")
    assert.are.equal("/package", result.cwd)
    assert.are.equal("/package", result.program)
    assert.is_nil(result.args)
    assert.are.equal(1, calls)
  end)

  it("preserves functions and metatable defaults", function()
    local dynamic = function()
      return "value"
    end
    local config = setmetatable({ args = { "-test.v" }, dynamic = dynamic }, {
      __index = { type = "go" },
    })
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        return config
      end,
    })
    local result = dap.get_dap_config("/package", "^TestA$")
    assert.are.equal("go", result.type)
    assert.are.equal(dynamic, result.dynamic)
    assert.are.same({ "-test.v" }, config.args)
    assert.are.same({ "-test.v", "-test.run", "^TestA$" }, result.args)
  end)

  it("isolates nested configuration tables between runs", function()
    local config = { env = { APP_MODE = "test" } }
    options.setup({ dap_mode = "manual", dap_manual_config = config })

    local first = dap.get_dap_config("/one", nil)
    first.env.APP_MODE = "changed"
    local second = dap.get_dap_config("/two", nil)

    assert.are.equal("test", config.env.APP_MODE)
    assert.are.equal("test", second.env.APP_MODE)
  end)

  it("keeps a configured cwd while overriding program", function()
    local config = { cwd = "/workspace", program = "/original" }
    options.setup({ dap_mode = "manual", dap_manual_config = config })

    local result = dap.get_dap_config("/package", nil)

    assert.are.equal("/workspace", result.cwd)
    assert.are.equal("/package", result.program)
    assert.are.equal("/original", config.program)
  end)

  it("keeps a cwd returned by a configuration function", function()
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        return { cwd = "/workspace" }
      end,
    })

    local result = dap.get_dap_config("/package", nil)

    assert.are.equal("/workspace", result.cwd)
    assert.are.equal("/package", result.program)
  end)

  it("reports an invalid result from the configuration function", function()
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        return nil
      end,
    })

    assert.has_error(function()
      dap.get_dap_config("/package", nil)
    end, "dap_manual_config must be, or return, a table; got: nil")
  end)

  it("uses a unique session name for each debug run", function()
    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { name = "Debug go tests", type = "go" },
    })

    -- Act
    local first = dap.get_dap_config("/pkg/a", "^TestA$")
    local second = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    assert.is_truthy(first.name:match("^Debug go tests #%d+$"))
    assert.is_truthy(second.name:match("^Debug go tests #%d+$"))
    assert.are_not_equal(first.name, second.name)
  end)

  it("assigns a unique default name when manual config omits name", function()
    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "go" },
    })

    -- Act
    local first = dap.get_dap_config("/pkg/a", "^TestA$")
    local second = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    assert.is_truthy(first.name:match("^Neotest%-golang #%d+$"))
    assert.is_truthy(second.name:match("^Neotest%-golang #%d+$"))
    assert.are_not_equal(first.name, second.name)
  end)

  it(
    "defaults dlvCwd to test_path while preserving an explicit dlvCwd",
    function()
      -- Arrange
      options.setup({
        dap_mode = "manual",
        dap_manual_config = { type = "go" },
      })

      -- Act
      local defaulted = dap.get_dap_config("/pkg/nested", "^TestNested$")
      options.setup({
        dap_mode = "manual",
        dap_manual_config = { type = "go", dlvCwd = "/custom/cwd" },
      })
      local explicit = dap.get_dap_config("/pkg/nested", "^TestNested$")

      -- Assert
      assert.are_equal("/pkg/nested", defaulted.dlvCwd)
      assert.are_equal("/custom/cwd", explicit.dlvCwd)
    end
  )

  it("allows missing type", function()
    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { request = "launch" },
    })

    -- Act
    local result = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    -- BUG: should error when dap_manual_config.type is missing or empty
    assert.is_nil(result.type)
  end)

  it("allows missing request", function()
    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "go" },
    })

    -- Act
    local result = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    -- BUG: should error when dap_manual_config.request is missing or empty
    assert.is_nil(result.request)
  end)

  it("allows unregistered or invalid dap adapter for config type", function()
    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "delve", request = "launch" },
    })

    -- Act
    local missing = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    -- BUG: should error when require("dap").adapters[config.type] is missing
    assert.are_equal("delve", missing.type)

    -- Arrange
    fake_dap.adapters.go = true
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "go", request = "launch" },
    })

    -- Act
    local invalid = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    -- BUG: should error when require("dap").adapters[config.type] is not a table or function
    assert.are_equal("go", invalid.type)
  end)

  it(
    "drops metatable-inherited keys on vim.tbl_extend and mutates inherited args",
    function()
      -- Arrange
      local defaults = {
        type = "go",
        request = "launch",
        args = { "-test.v" },
      }
      local config = setmetatable({}, { __index = defaults })
      options.setup({
        dap_mode = "manual",
        dap_manual_config = config,
      })

      -- Act
      local result = dap.get_dap_config("/pkg/a", "^TestA$")
      local extended = vim.tbl_extend("force", result, {})

      -- Assert
      -- BUG: inherited keys should be materialized so Neotest's vim.tbl_extend keeps them
      assert.is_nil(extended.type)
      assert.is_nil(extended.request)
      -- BUG: defaults.args should remain { "-test.v" } without mutation
      assert.are_same({ "-test.v", "-test.run", "^TestA$" }, defaults.args)
    end
  )
end)
