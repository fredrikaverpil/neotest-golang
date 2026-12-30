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
    assert.are_same({
      type = "go",
      name = "Neotest-golang",
      request = "launch",
      mode = "test",
      program = "/pkg/a",
      outputMode = "remote",
      args = { "-test.run", "^TestA$" },
      buildFlags = "-tags=integration",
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
      dap.get_dap_config("/pkg/a", nil)
      dap.setup_debugging("/pkg/a")
      listeners.after.event_terminated["neotest-golang-debug"]()

      dap.get_dap_config("/pkg/b", nil)
      dap.setup_debugging("/pkg/b")
      listeners.after.event_terminated["neotest-golang-debug"]()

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
      dap.get_dap_config("/pkg/a", nil)
      dap.setup_debugging("/pkg/a")
      listeners.after.event_terminated["neotest-golang-debug"]()

      dap.get_dap_config("/pkg/b", nil)
      dap.setup_debugging("/pkg/b")
      listeners.after.event_terminated["neotest-golang-debug"]()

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
    listeners.after.event_terminated["neotest-golang-debug"]()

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

      -- Assert
      -- BUG: reset should be attached to res.after so neotest's dap strategy runs it on all exit paths
      assert.is_nil(res.after)
      -- BUG: no global event_terminated listener should be registered
      assert.is_not_nil(
        listeners.after.event_terminated["neotest-golang-debug"]
      )
    end
  )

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
end)
