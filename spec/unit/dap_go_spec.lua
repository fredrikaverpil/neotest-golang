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
    local ok, res = pcall(dap.get_dap_config, "/pkg/a", "^TestA$")

    -- Assert
    assert.is_true(ok)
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
      dap.setup_debugging("/pkg/a")
      listeners.after.event_terminated["neotest-golang-debug"]()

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
      dap.setup_debugging("/pkg/a")
      listeners.after.event_terminated["neotest-golang-debug"]()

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

  it("preserves user-supplied delve.cwd", function()
    -- Arrange
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = { delve = { cwd = "/custom" } },
    })

    -- Act
    dap.setup_debugging("/pkg/a")
    listeners.after.event_terminated["neotest-golang-debug"]()

    -- Assert
    -- BUG: user-supplied delve.cwd "/custom" should be preserved instead of overwritten with "/pkg/a"
    assert.are_same({ delve = { cwd = "/pkg/a" } }, setup_calls[1])
    assert.are_same({ delve = { cwd = "/custom" } }, setup_calls[2])
  end)

  for _, tc in ipairs({
    {
      name = "get_dap_config",
      act = function()
        return pcall(dap.get_dap_config, "/pkg/a", "^TestA$")
      end,
    },
    {
      name = "setup_debugging",
      act = function()
        return pcall(dap.setup_debugging, "/pkg/a")
      end,
    },
  }) do
    it(
      "errors clearly in "
        .. tc.name
        .. " when dap_go_opts function returns nil",
      function()
        -- Arrange
        options.setup({
          dap_mode = "dap-go",
          dap_go_opts = function()
            return nil
          end,
        })

        -- Act
        local ok, err = tc.act()

        -- Assert
        assert.is_false(ok)
        assert.is_truthy(
          err:match("dap_go_opts must be, or return, a table; got: nil")
        )
      end
    )
  end
end)
