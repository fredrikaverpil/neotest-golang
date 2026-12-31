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
      local config = { type = "go", request = "launch", args = { "-test.v" } }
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
      assert.are.same(
        { type = "go", request = "launch", args = { "-test.v" } },
        config
      )
      assert.are.equal("/one", a.cwd)
      assert.are.equal("/two", b.cwd)
      assert.are.equal("/three", all.cwd)
    end
  )

  it("sets cwd and program on a function-provided configuration", function()
    local config = { type = "go", request = "launch", args = { "-test.v" } }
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
    assert.are.same(
      { type = "go", request = "launch", args = { "-test.v" } },
      config
    )
  end)

  it("calls the configuration function only once per run", function()
    local calls = 0
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        calls = calls + 1
        return { type = "go", request = "launch" }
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
      __index = { type = "go", request = "launch" },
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
    local config = {
      type = "go",
      request = "launch",
      env = { APP_MODE = "test" },
    }
    options.setup({ dap_mode = "manual", dap_manual_config = config })

    local first = dap.get_dap_config("/one", nil)
    first.env.APP_MODE = "changed"
    local second = dap.get_dap_config("/two", nil)

    assert.are.equal("test", config.env.APP_MODE)
    assert.are.equal("test", second.env.APP_MODE)
  end)

  it("keeps a configured cwd while overriding program", function()
    local config = {
      type = "go",
      request = "launch",
      cwd = "/workspace",
      program = "/original",
    }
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
        return { type = "go", request = "launch", cwd = "/workspace" }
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
      dap_manual_config = {
        name = "Debug go tests",
        type = "go",
        request = "launch",
      },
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
      dap_manual_config = { type = "go", request = "launch" },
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
        dap_manual_config = { type = "go", request = "launch" },
      })

      -- Act
      local defaulted = dap.get_dap_config("/pkg/nested", "^TestNested$")
      options.setup({
        dap_mode = "manual",
        dap_manual_config = {
          type = "go",
          request = "launch",
          dlvCwd = "/custom/cwd",
        },
      })
      local explicit = dap.get_dap_config("/pkg/nested", "^TestNested$")

      -- Assert
      assert.are_equal("/pkg/nested", defaulted.dlvCwd)
      assert.are_equal("/custom/cwd", explicit.dlvCwd)
    end
  )

  it("errors on missing, empty, or non-string type", function()
    for _, bad_config in ipairs({
      {},
      { request = "launch" },
      { type = "", request = "launch" },
      { type = 123, request = "launch" },
    }) do
      -- Arrange
      options.setup({
        dap_mode = "manual",
        dap_manual_config = bad_config,
      })

      -- Act & Assert
      assert.has_error(function()
        dap.get_dap_config("/pkg/a", "^TestA$")
      end, "dap_manual_config.type must be a non-empty string")
    end
  end)

  it("errors on missing, empty, or non-string request", function()
    for _, bad_config in ipairs({
      { type = "go" },
      { type = "go", request = "" },
      { type = "go", request = true },
    }) do
      -- Arrange
      options.setup({
        dap_mode = "manual",
        dap_manual_config = bad_config,
      })

      -- Act & Assert
      assert.has_error(function()
        dap.get_dap_config("/pkg/a", "^TestA$")
      end, "dap_manual_config.request must be a non-empty string")
    end
  end)

  it("errors when nvim-dap is not installed", function()
    -- Arrange
    local orig_preload = package.preload["dap"]
    package.loaded["dap"] = nil
    package.preload["dap"] = function()
      error("module 'dap' not found")
    end
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "go", request = "launch" },
    })

    -- Act & Assert
    local ok, err = pcall(function()
      dap.get_dap_config("/pkg/a", "^TestA$")
    end)
    package.preload["dap"] = orig_preload
    assert.is_false(ok)
    assert.is_truthy(
      tostring(err):find(
        "You must have mfussenegger/nvim-dap installed to use DAP strategy.",
        1,
        true
      )
    )
  end)

  it("errors when dap adapter for config type is missing or invalid", function()
    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "delve", request = "launch" },
    })

    -- Act & Assert
    assert.has_error(
      function()
        dap.get_dap_config("/pkg/a", "^TestA$")
      end,
      "No valid DAP adapter configured for dap_manual_config.type `delve` in require('dap').adapters."
    )

    -- Arrange
    fake_dap.adapters.go = true
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "go", request = "launch" },
    })

    -- Act & Assert
    assert.has_error(
      function()
        dap.get_dap_config("/pkg/a", "^TestA$")
      end,
      "No valid DAP adapter configured for dap_manual_config.type `go` in require('dap').adapters."
    )
  end)

  it("skips eager adapter check when before hook is a function", function()
    -- Arrange
    local before = function()
      fake_dap.adapters.delve = { type = "server", port = 38697 }
    end
    options.setup({
      dap_mode = "manual",
      dap_manual_config = {
        type = "delve",
        request = "launch",
        before = before,
      },
    })

    -- Act
    local result = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    assert.are_equal("delve", result.type)
    assert.are_equal(before, result.before)
  end)

  it(
    "materializes metatable-inherited keys for vim.tbl_extend and isolates inherited args",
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
      local first = dap.get_dap_config("/pkg/a", "^TestA$")
      local second = dap.get_dap_config("/pkg/b", "^TestB$")
      local extended = vim.tbl_extend("force", first, {})

      -- Assert
      assert.are_same({
        type = "go",
        request = "launch",
        mode = "test",
        outputMode = "remote",
        name = first.name,
        program = "/pkg/a",
        cwd = "/pkg/a",
        dlvCwd = "/pkg/a",
        args = { "-test.v", "-test.run", "^TestA$" },
      }, extended)
      assert.are_same({ "-test.v", "-test.run", "^TestB$" }, second.args)
      assert.are_same({ "-test.v" }, defaults.args)
    end
  )

  it(
    "defaults mode on launch and outputMode when stdoutTo/stderrTo are unset",
    function()
      -- Arrange & Act: default launch
      options.setup({
        dap_mode = "manual",
        dap_manual_config = { type = "go", request = "launch" },
      })
      local defaulted = dap.get_dap_config("/pkg/a", "^TestA$")

      -- Arrange & Act: explicit values
      options.setup({
        dap_mode = "manual",
        dap_manual_config = {
          type = "go",
          request = "launch",
          mode = "debug",
          outputMode = "local",
        },
      })
      local explicit = dap.get_dap_config("/pkg/a", "^TestA$")

      -- Arrange & Act: attach request
      options.setup({
        dap_mode = "manual",
        dap_manual_config = { type = "go", request = "attach" },
      })
      local attach = dap.get_dap_config("/pkg/a", "^TestA$")

      -- Arrange & Act: stdoutTo / stderrTo
      options.setup({
        dap_mode = "manual",
        dap_manual_config = {
          type = "go",
          request = "launch",
          stdoutTo = "/tmp/out.log",
        },
      })
      local with_stdout = dap.get_dap_config("/pkg/a", "^TestA$")

      -- Assert
      assert.are_equal("test", defaulted.mode)
      assert.are_equal("remote", defaulted.outputMode)
      assert.are_equal("debug", explicit.mode)
      assert.are_equal("local", explicit.outputMode)
      assert.is_nil(attach.mode)
      assert.are_equal("remote", attach.outputMode)
      assert.is_nil(with_stdout.outputMode)
    end
  )

  it(
    "wraps function-valued args when test_name_regex is set and preserves it when nil",
    function()
      -- Arrange
      local shared = { "-test.v" }
      local args_fn = function()
        return shared
      end
      options.setup({
        dap_mode = "manual",
        dap_manual_config = {
          type = "go",
          request = "launch",
          args = args_fn,
        },
      })

      -- Act
      local with_regex = dap.get_dap_config("/pkg/a", "^TestA$")
      local without_regex = dap.get_dap_config("/pkg/a", nil)

      -- Assert
      assert.is_function(with_regex.args)
      assert.are_same({ "-test.v", "-test.run", "^TestA$" }, with_regex.args())
      assert.are_same({ "-test.v" }, shared)
      assert.are_equal(args_fn, without_regex.args)
    end
  )

  it(
    "handles function-valued args returning nil, dap.ABORT, or invalid types",
    function()
      -- Arrange & Act: nil return
      options.setup({
        dap_mode = "manual",
        dap_manual_config = {
          type = "go",
          request = "launch",
          args = function()
            return nil
          end,
        },
      })
      local nil_result = dap.get_dap_config("/pkg/a", "^TestA$")
      assert.are_same({ "-test.run", "^TestA$" }, nil_result.args())

      -- Arrange & Act: dap.ABORT return
      options.setup({
        dap_mode = "manual",
        dap_manual_config = {
          type = "go",
          request = "launch",
          args = function()
            return fake_dap.ABORT
          end,
        },
      })
      local abort_result = dap.get_dap_config("/pkg/a", "^TestA$")
      assert.has_error(
        function()
          abort_result.args()
        end,
        "dap_manual_config.args returned dap.ABORT, which is not supported under Neotest."
      )

      -- Arrange & Act: string and coroutine returns
      for _, case in ipairs({
        { val = "-test.v", got = "string" },
        { val = coroutine.create(function() end), got = "thread" },
      }) do
        options.setup({
          dap_mode = "manual",
          dap_manual_config = {
            type = "go",
            request = "launch",
            args = function()
              return case.val
            end,
          },
        })
        local bad_result = dap.get_dap_config("/pkg/a", "^TestA$")
        assert.has_error(
          function()
            bad_result.args()
          end,
          "dap_manual_config.args function must return a table or nil; got: "
            .. case.got
        )
      end
    end
  )

  it("errors on non-table, non-function args regardless of regex", function()
    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = {
        type = "go",
        request = "launch",
        args = "-test.v",
      },
    })

    -- Act & Assert
    assert.has_error(function()
      dap.get_dap_config("/pkg/a", nil)
    end, "dap_manual_config.args must be a table or function; got: string")
    assert.has_error(function()
      dap.get_dap_config("/pkg/a", "^TestA$")
    end, "dap_manual_config.args must be a table or function; got: string")
  end)

  it("crashes on boolean/table name and keeps empty name", function()
    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "go", request = "launch", name = true },
    })

    -- Act & Assert
    -- BUG: non-string name should fall back to "Neotest-golang"
    assert.has_error(function()
      dap.get_dap_config("/pkg/a", "^TestA$")
    end)

    -- Arrange
    options.setup({
      dap_mode = "manual",
      dap_manual_config = { type = "go", request = "launch", name = "" },
    })

    -- Act
    local empty_name = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    -- BUG: empty string name should fall back to "Neotest-golang"
    assert.is_truthy(empty_name.name:match("^ #%d+$"))
  end)
end)
