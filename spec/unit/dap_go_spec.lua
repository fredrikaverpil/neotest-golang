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

    package.loaded["dap"] = { listeners = listeners }
    package.loaded["dap-go"] = {
      setup = function(opts)
        table.insert(setup_calls, vim.deepcopy(opts))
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
    assert.is_function(res.after)
    assert.is_truthy(res.name:match("^Neotest%-golang #%d+$"))
    assert.are_same({
      type = "go",
      name = res.name,
      request = "launch",
      mode = "test",
      program = "/pkg/a",
      outputMode = "remote",
      args = { "-test.run", "^TestA$" },
      buildFlags = "-tags=integration",
      after = res.after,
    }, res)
  end)

  it(
    "does not mutate table-form dap_go_opts or leak stale cwd on reset",
    function()
      -- Arrange
      local user_opts = { delve = { build_flags = "-tags=unit" } }
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = user_opts,
      })

      -- Act
      local res1 = dap.get_dap_config("/pkg/a", nil)
      dap.setup_debugging("/pkg/a")
      res1.after()

      local res2 = dap.get_dap_config("/pkg/b", nil)
      dap.setup_debugging("/pkg/b")
      res2.after()

      -- Assert
      assert.are_same(
        { delve = { build_flags = "-tags=unit", cwd = "/pkg/a" } },
        setup_calls[1]
      )
      assert.are_same(
        { delve = { build_flags = "-tags=unit" } },
        setup_calls[2]
      )
      assert.are_same(
        { delve = { build_flags = "-tags=unit", cwd = "/pkg/b" } },
        setup_calls[3]
      )
      assert.are_same(
        { delve = { build_flags = "-tags=unit" } },
        setup_calls[4]
      )
      assert.are_same({ delve = { build_flags = "-tags=unit" } }, user_opts)
    end
  )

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
      dap.setup_debugging("/pkg/a")
      res1.after()

      local res2 = dap.get_dap_config("/pkg/b", nil)
      dap.setup_debugging("/pkg/b")
      res2.after()

      -- Assert
      assert.are_same({ delve = { cwd = "/pkg/a" } }, setup_calls[1])
      assert.are_same({}, setup_calls[2])
      assert.are_same({ delve = { cwd = "/pkg/b" } }, setup_calls[3])
      assert.are_same({}, setup_calls[4])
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
    dap.setup_debugging("/pkg/a")
    res.after()

    -- Assert
    assert.are_equal("-tags=integration", res.buildFlags)
    assert.are_same(
      { delve = { build_flags = "-tags=integration", cwd = "/pkg/a" } },
      setup_calls[1]
    )
    assert.are_same(
      { delve = { build_flags = "-tags=integration" } },
      setup_calls[2]
    )
    assert.are_equal(1, calls)
  end)

  it(
    "resets dap-go via dap_config.after instead of a global event_terminated listener",
    function()
      -- Arrange
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = {},
      })

      -- Act
      local res = dap.get_dap_config("/pkg/a", "^TestA$")
      res.after()

      -- Assert
      assert.is_function(res.after)
      assert.is_nil(listeners.after.event_terminated["neotest-golang-debug"])
      assert.are_same({}, setup_calls[2])
    end
  )

  it(
    "does not duplicate dap.configurations.go entries on setup and reset",
    function()
      -- Arrange
      local fake_dap = {
        listeners = listeners,
        configurations = {
          go = { { type = "go", name = "Debug" } },
        },
      }
      package.loaded["dap"] = fake_dap
      package.loaded["dap-go"] = {
        setup = function(opts)
          table.insert(setup_calls, vim.deepcopy(opts))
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
      local res = dap.get_dap_config("/pkg/a", nil)
      res.after()

      -- Assert
      assert.are_same({
        { type = "go", name = "Debug" },
      }, fake_dap.configurations.go)
    end
  )

  it(
    "initializes dap.configurations.go when nil without duplicating on reset",
    function()
      -- Arrange
      local fake_dap = {
        listeners = listeners,
        configurations = {},
      }
      package.loaded["dap"] = fake_dap
      package.loaded["dap-go"] = {
        setup = function(opts)
          table.insert(setup_calls, vim.deepcopy(opts))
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
      local res = dap.get_dap_config("/pkg/a", nil)
      res.after()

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
    local ok, err = pcall(dap.get_dap_config, "/pkg/a", nil)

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
end)
