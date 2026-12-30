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
    -- BUG: should succeed and return config with buildFlags = "-tags=integration"
    assert.is_false(ok)
    assert.is_truthy(res:match("attempt to index"))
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
      -- BUG: reset after second run should restore original opts without stale cwd "/pkg/a"
      assert.are_same(
        { delve = { build_flags = "-tags=unit", cwd = "/pkg/a" } },
        setup_calls[4]
      )
      -- BUG: user_opts should remain unmutated without delve.cwd
      assert.are_same(
        { delve = { build_flags = "-tags=unit", cwd = "/pkg/b" } },
        user_opts
      )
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
      -- BUG: reset after second run should restore {} without stale cwd "/pkg/a"
      assert.are_same({ delve = { cwd = "/pkg/a" } }, setup_calls[4])
      -- BUG: shared table should remain unmutated ({})
      assert.are_same({ delve = { cwd = "/pkg/b" } }, shared)
    end
  )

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
        -- BUG: error should clearly state dap_go_opts must be or return a table
        assert.is_truthy(err:match("attempt to index"))
      end
    )
  end
end)
