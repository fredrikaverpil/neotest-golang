local _ = require("plenary")
local dap = require("neotest-golang.features.dap")
local options = require("neotest-golang.options")

describe("dap-go configuration", function()
  local orig_dap
  local orig_dap_go
  local setup_calls
  local listeners

  before_each(function()
    orig_dap = package.loaded["dap"]
    orig_dap_go = package.loaded["dap-go"]
    setup_calls = {}
    listeners = { after = { event_terminated = {} } }

    local fake_dap = {
      listeners = listeners,
      adapters = {},
      configurations = {},
    }
    package.loaded["dap"] = fake_dap
    package.loaded["dap-go"] = {
      setup = function(opts)
        table.insert(setup_calls, vim.deepcopy(opts))
        fake_dap.adapters.go = function() end
      end,
    }
  end)

  after_each(function()
    package.loaded["dap"] = orig_dap
    package.loaded["dap-go"] = orig_dap_go
    options.set({ dap_mode = "dap-go", dap_go_opts = {} })
  end)

  it("resolves function-form dap_go_opts in get_dap_config", function()
    -- Arrange
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = function()
        return { delve = { build_flags = "-tags=integration" } }
      end,
    })

    -- Act
    local res = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    assert.is_function(res.before)
    assert.is_function(res.after)
    assert.is_truthy(res.name:match("^Neotest%-golang #%d+$"))
    assert.are_same({
      type = "go",
      name = res.name,
      request = "launch",
      mode = "test",
      program = "/pkg/a",
      dlvCwd = "/pkg/a",
      outputMode = "remote",
      args = { "-test.run", "^TestA$" },
      buildFlags = "-tags=integration",
      before = res.before,
      after = res.after,
    }, res)
  end)

  it("does not mutate table-form dap_go_opts across runs", function()
    -- Arrange
    local user_opts = { delve = { build_flags = "-tags=unit" } }
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = user_opts,
    })

    -- Act
    local res1 = dap.get_dap_config("/pkg/a", nil)
    res1.before()
    res1.after()

    local res2 = dap.get_dap_config("/pkg/b", nil)
    res2.before()
    res2.after()

    -- Assert
    assert.are_equal("/pkg/a", res1.dlvCwd)
    assert.are_equal("/pkg/b", res2.dlvCwd)
    assert.are_same({ delve = { build_flags = "-tags=unit" } }, setup_calls[1])
    assert.are_same({ delve = { build_flags = "-tags=unit" } }, setup_calls[2])
    assert.are_same({ delve = { build_flags = "-tags=unit" } }, user_opts)
  end)

  it(
    "does not mutate cached table returned by function-form dap_go_opts",
    function()
      -- Arrange
      local shared = {}
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = function()
          return shared
        end,
      })

      -- Act
      local res1 = dap.get_dap_config("/pkg/a", nil)
      res1.before()
      res1.after()

      local res2 = dap.get_dap_config("/pkg/b", nil)
      res2.before()
      res2.after()

      -- Assert
      assert.are_equal("/pkg/a", res1.dlvCwd)
      assert.are_equal("/pkg/b", res2.dlvCwd)
      assert.are_same({}, setup_calls[1])
      assert.are_same({}, setup_calls[2])
      assert.are_same({}, shared)
    end
  )

  it("calls function-form dap_go_opts only once per debug run", function()
    -- Arrange
    local calls = 0
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = function()
        calls = calls + 1
        return { delve = { build_flags = "-tags=integration" } }
      end,
    })

    -- Act
    local res = dap.get_dap_config("/pkg/a", "^TestA$")
    res.before()
    res.after()

    -- Assert
    assert.are_equal("-tags=integration", res.buildFlags)
    assert.are_equal("/pkg/a", res.dlvCwd)
    assert.are_same(
      { delve = { build_flags = "-tags=integration" } },
      setup_calls[1]
    )
    assert.are_equal(1, #setup_calls)
    assert.are_equal(1, calls)
  end)

  it("attaches before and after hooks on dap_config", function()
    -- Arrange
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = {},
    })

    -- Act
    local res = dap.get_dap_config("/pkg/a", "^TestA$")
    res.before()
    res.after()

    -- Assert
    assert.is_function(res.before)
    assert.is_function(res.after)
    assert.are_equal(1, #setup_calls)
  end)

  it("does not duplicate dap.configurations.go entries across runs", function()
    -- Arrange
    local fake_dap = {
      listeners = listeners,
      adapters = {},
      configurations = {
        go = { { type = "go", name = "Debug" } },
      },
    }
    package.loaded["dap"] = fake_dap
    package.loaded["dap-go"] = {
      setup = function(opts)
        table.insert(setup_calls, vim.deepcopy(opts))
        fake_dap.adapters.go = function() end
        if fake_dap.configurations.go == nil then
          fake_dap.configurations.go = {}
        end
        table.insert(
          fake_dap.configurations.go,
          { type = "go", name = "Debug" }
        )
      end,
    }
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = {},
    })

    -- Act
    local res1 = dap.get_dap_config("/pkg/a", nil)
    res1.before()
    res1.after()
    local res2 = dap.get_dap_config("/pkg/b", nil)
    res2.before()
    res2.after()

    -- Assert
    assert.are_same({
      { type = "go", name = "Debug" },
    }, fake_dap.configurations.go)
  end)

  it(
    "initializes dap.configurations.go when nil without duplicating across runs",
    function()
      -- Arrange
      local fake_dap = {
        listeners = listeners,
        adapters = {},
        configurations = {},
      }
      package.loaded["dap"] = fake_dap
      package.loaded["dap-go"] = {
        setup = function(opts)
          table.insert(setup_calls, vim.deepcopy(opts))
          fake_dap.adapters.go = function() end
          if fake_dap.configurations.go == nil then
            fake_dap.configurations.go = {}
          end
          table.insert(
            fake_dap.configurations.go,
            { type = "go", name = "Debug" }
          )
        end,
      }
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = {},
      })

      -- Act
      local res1 = dap.get_dap_config("/pkg/a", nil)
      res1.before()
      res1.after()
      local res2 = dap.get_dap_config("/pkg/b", nil)
      res2.before()
      res2.after()

      -- Assert
      assert.are_same({
        { type = "go", name = "Debug" },
      }, fake_dap.configurations.go)
    end
  )

  it("restores dap.configurations.go if dap-go.setup throws", function()
    -- Arrange
    local existing = { { type = "go", name = "Debug" } }
    local fake_dap = {
      listeners = listeners,
      adapters = {},
      configurations = { go = existing },
    }
    package.loaded["dap"] = fake_dap
    package.loaded["dap-go"] = {
      setup = function()
        error("boom")
      end,
    }
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = {},
    })

    -- Act
    local res = dap.get_dap_config("/pkg/a", nil)
    local ok, err = pcall(res.before)

    -- Assert
    assert.is_false(ok)
    assert.is_truthy(err:match("boom"))
    assert.are_equal(existing, fake_dap.configurations.go)
  end)

  it("errors clearly when dap_go_opts function returns nil", function()
    -- Arrange
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = function()
        return nil
      end,
    })

    -- Act
    local ok, err = pcall(dap.get_dap_config, "/pkg/a", "^TestA$")

    -- Assert
    assert.is_false(ok)
    assert.is_truthy(
      err:match("dap_go_opts must be, or return, a table; got: nil")
    )
  end)

  it("uses a unique session name for each debug run", function()
    -- Arrange
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = {},
    })

    -- Act
    local first = dap.get_dap_config("/pkg/a", "^TestA$")
    local second = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Assert
    assert.is_truthy(first.name:match("^Neotest%-golang #%d+$"))
    assert.is_truthy(second.name:match("^Neotest%-golang #%d+$"))
    assert.are_not_equal(first.name, second.name)
  end)

  it("sets dlvCwd to test_path instead of mutating delve.cwd", function()
    -- Arrange
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = { delve = { cwd = "nested" } },
    })

    -- Act
    local res = dap.get_dap_config("/pkg/nested", "^TestNested$")
    local before_setup_count = #setup_calls
    res.before()

    -- Assert
    assert.are_equal("/pkg/nested", res.dlvCwd)
    assert.are_equal(0, before_setup_count)
    assert.are_same({ delve = { cwd = "nested" } }, setup_calls[1])
  end)

  it(
    "preserves a pre-existing dap.adapters.go when dap_go_opts is empty",
    function()
      -- Arrange
      local user_adapter = function() end
      local fake_dap = {
        listeners = listeners,
        adapters = { go = user_adapter },
        configurations = {},
      }
      package.loaded["dap"] = fake_dap
      package.loaded["dap-go"] = {
        setup = function(opts)
          table.insert(setup_calls, vim.deepcopy(opts))
          fake_dap.adapters.go = function() end
        end,
      }
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = {},
      })

      -- Act
      local res = dap.get_dap_config("/pkg/a", "^TestA$")
      res.before()
      res.after()

      -- Assert
      assert.are_equal(0, #setup_calls)
      assert.are_equal(user_adapter, fake_dap.adapters.go)
    end
  )

  it(
    "restores user adapter after custom dap_go_opts and reapplies on run_last",
    function()
      -- Arrange
      local user_adapter = function() end
      local fake_dap = {
        listeners = listeners,
        adapters = { go = user_adapter },
        configurations = {},
      }
      package.loaded["dap"] = fake_dap
      package.loaded["dap-go"] = {
        setup = function(opts)
          table.insert(setup_calls, vim.deepcopy(opts))
          fake_dap.adapters.go = function() end
        end,
      }
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = { delve = { build_flags = "-tags=integration" } },
      })

      -- Act
      local res = dap.get_dap_config("/pkg/a", "^TestA$")
      res.before()
      local active_adapter = fake_dap.adapters.go
      res.after()
      local restored_after_first = fake_dap.adapters.go

      -- Simulate dap.run_last() re-invoking before() and after()
      res.before()
      local active_on_rerun = fake_dap.adapters.go
      res.after()

      -- Assert
      assert.are_not_equal(user_adapter, active_adapter)
      assert.are_equal(user_adapter, restored_after_first)
      assert.are_not_equal(user_adapter, active_on_rerun)
      assert.are_equal(user_adapter, fake_dap.adapters.go)
      assert.are_equal(2, #setup_calls)
    end
  )

  it(
    "does not leak custom dap_go_opts into a later run with empty opts",
    function()
      -- Arrange
      local fake_dap = {
        listeners = listeners,
        adapters = {},
        configurations = {},
      }
      package.loaded["dap"] = fake_dap
      package.loaded["dap-go"] = {
        setup = function(opts)
          table.insert(setup_calls, vim.deepcopy(opts))
          fake_dap.adapters.go = function() end
        end,
      }
      local current_opts = { delve = { path = "/custom/dlv" } }
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = function()
          return current_opts
        end,
      })

      -- Act
      local res1 = dap.get_dap_config("/pkg/a", "^TestA$")
      res1.before()
      res1.after()
      current_opts = {}
      local res2 = dap.get_dap_config("/pkg/b", "^TestB$")
      res2.before()
      res2.after()

      -- Assert
      assert.are_equal(2, #setup_calls)
      assert.are_same({ delve = { path = "/custom/dlv" } }, setup_calls[1])
      assert.are_same({}, setup_calls[2])
    end
  )

  it(
    "restores user adapter across overlapping runs ending in either order",
    function()
      -- Arrange
      local user_adapter = function() end
      local fake_dap = {
        listeners = listeners,
        adapters = { go = user_adapter },
        configurations = {},
      }
      package.loaded["dap"] = fake_dap
      package.loaded["dap-go"] = {
        setup = function(opts)
          table.insert(setup_calls, vim.deepcopy(opts))
          fake_dap.adapters.go = function() end
        end,
      }
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = { delve = { build_flags = "-tags=a" } },
      })

      -- Act (first finishes before second)
      local res1 = dap.get_dap_config("/pkg/a", "^TestA$")
      local res2 = dap.get_dap_config("/pkg/b", "^TestB$")
      res1.before()
      res2.before()
      res1.after()
      res2.after()
      local after_fifo = fake_dap.adapters.go

      -- Act (second finishes before first)
      local res3 = dap.get_dap_config("/pkg/a", "^TestA$")
      local res4 = dap.get_dap_config("/pkg/b", "^TestB$")
      res3.before()
      res4.before()
      res4.after()
      res3.after()

      -- Assert
      assert.are_equal(user_adapter, after_fifo)
      assert.are_equal(user_adapter, fake_dap.adapters.go)
    end
  )

  it(
    "restores user adapter if dap-go.setup throws after replacing it",
    function()
      -- Arrange
      local user_adapter = function() end
      local fake_dap = {
        listeners = listeners,
        adapters = { go = user_adapter },
        configurations = {},
      }
      package.loaded["dap"] = fake_dap
      package.loaded["dap-go"] = {
        setup = function()
          fake_dap.adapters.go = function() end
          error("boom")
        end,
      }
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = { delve = { build_flags = "-tags=a" } },
      })

      -- Act
      local res = dap.get_dap_config("/pkg/a", nil)
      local ok, err = pcall(res.before)

      -- Assert
      assert.is_false(ok)
      assert.is_truthy(err:match("boom"))
      assert.are_equal(user_adapter, fake_dap.adapters.go)
    end
  )

  it("errors clearly when dap_go_opts is false", function()
    -- Arrange
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = false,
    })

    -- Act
    local ok, err = pcall(dap.get_dap_config, "/pkg/a", "^TestA$")

    -- Assert
    assert.is_false(ok)
    assert.is_truthy(
      err:match("dap_go_opts must be, or return, a table; got: boolean")
    )
  end)

  it("errors clearly when nvim-dap is not installed", function()
    -- Arrange
    local orig_preload = package.preload["dap"]
    package.loaded["dap"] = nil
    package.preload["dap"] = function()
      error("module 'dap' not found")
    end
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = {},
    })

    -- Act
    local ok, err = pcall(dap.get_dap_config, "/pkg/a", "^TestA$")
    package.preload["dap"] = orig_preload

    -- Assert
    assert.is_false(ok)
    assert.is_truthy(
      tostring(err):find(
        "You must have mfussenegger/nvim-dap installed to use DAP strategy.",
        1,
        true
      )
    )
  end)

  it("errors clearly when nvim-dap-go is not installed", function()
    -- Arrange
    local orig_preload = package.preload["dap-go"]
    package.loaded["dap-go"] = nil
    package.preload["dap-go"] = function()
      error("module 'dap-go' not found")
    end
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = {},
    })

    -- Act
    local ok, err = pcall(dap.get_dap_config, "/pkg/a", "^TestA$")
    package.preload["dap-go"] = orig_preload

    -- Assert
    assert.is_false(ok)
    assert.is_truthy(
      tostring(err):find(
        "You must have leoluz/nvim-dap-go installed to use DAP strategy.",
        1,
        true
      )
    )
  end)

  it("errors cleanly when dap_mode is not a string", function()
    -- Arrange
    options.setup({
      dap_mode = function()
        return nil
      end,
    })

    -- Act
    local ok, err = pcall(dap.get_dap_config, "/pkg/a", "^TestA$")

    -- Assert
    assert.is_false(ok)
    assert.is_truthy(tostring(err):find("Got dap-mode: `nil`", 1, true))
  end)
end)
