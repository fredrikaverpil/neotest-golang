local _ = require("plenary")
local adapter = require("neotest-golang")
local dap = require("neotest-golang.features.dap")
local lib = require("neotest-golang.lib")
local options = require("neotest-golang.options")

describe("DAP build_spec", function()
  local orig_dap
  local orig_dap_go
  local orig_options
  local orig_golist_data
  local orig_test_cmd_with_regexp
  local orig_test_cmd_in_package
  local orig_stream_new

  before_each(function()
    orig_dap = package.loaded["dap"]
    orig_dap_go = package.loaded["dap-go"]
    orig_options = vim.deepcopy(options.get())
    orig_golist_data = lib.cmd.golist_data
    orig_test_cmd_with_regexp = lib.cmd.test_command_in_package_with_regexp
    orig_test_cmd_in_package = lib.cmd.test_command_in_package
    orig_stream_new = lib.stream.new
    package.loaded["dap"] = {
      adapters = { go = function() end },
      configurations = {},
    }
    package.loaded["dap-go"] = {
      setup = function() end,
    }
    options.setup({ dap_mode = "dap-go", dap_go_opts = {} })
  end)

  after_each(function()
    dap.reset_pending_run()
    package.loaded["dap"] = orig_dap
    package.loaded["dap-go"] = orig_dap_go
    lib.cmd.golist_data = orig_golist_data
    lib.cmd.test_command_in_package_with_regexp = orig_test_cmd_with_regexp
    lib.cmd.test_command_in_package = orig_test_cmd_in_package
    lib.stream.new = orig_stream_new
    options.set(orig_options)
  end)

  it("errors clearly when debugging a directory", function()
    -- Arrange
    local dir_path = vim.fn.getcwd() .. "/tests/go"
    local fake_tree = {
      data = function()
        return {
          id = dir_path,
          type = "dir",
          path = dir_path,
        }
      end,
    }

    -- Act
    local ok, err = pcall(adapter.build_spec, {
      tree = fake_tree,
      strategy = "dap",
    })

    -- Assert
    assert.is_false(ok)
    assert.is_truthy(err:match("Debugging a directory is not supported"))
  end)

  it("errors clearly when debugging a test file with no tests", function()
    -- Arrange
    local file_path = vim.fn.getcwd()
      .. "/tests/go/internal/notests/empty_test.go"
    local fake_tree = {
      data = function()
        return {
          id = file_path,
          type = "file",
          path = file_path,
        }
      end,
      children = function()
        return {}
      end,
    }

    -- Act
    local ok, err = pcall(adapter.build_spec, {
      tree = fake_tree,
      strategy = "dap",
    })

    -- Assert
    assert.is_false(ok)
    assert.is_truthy(err:match("No tests found in file to debug"))
  end)

  it(
    "errors clearly when file-level DAP finds no runnable test functions",
    function()
      -- Arrange
      local file_path = vim.fn.getcwd()
        .. "/tests/go/internal/notests/notest.go"
      local fake_tree = {
        data = function()
          return {
            id = file_path,
            type = "file",
            path = file_path,
          }
        end,
        children = function()
          return {
            {
              data = function()
                return {
                  id = file_path .. "::SuiteMethod",
                  type = "test",
                  path = file_path,
                }
              end,
            },
          }
        end,
      }

      -- Act
      local ok, err = pcall(adapter.build_spec, {
        tree = fake_tree,
        strategy = "dap",
      })

      -- Assert
      assert.is_false(ok)
      assert.is_truthy(
        err:match(
          "No runnable Go test functions found in file to debug%. Try debugging an individual test or the suite runner file instead%."
        )
      )
    end
  )

  it(
    "skips test command and stream setup when debugging a single test",
    function()
      -- Arrange
      local calls = { golist = 0, test_cmd = 0, stream = 0 }
      lib.cmd.golist_data = function(...)
        calls.golist = calls.golist + 1
        return orig_golist_data(...)
      end
      lib.cmd.test_command_in_package_with_regexp = function(...)
        calls.test_cmd = calls.test_cmd + 1
        return orig_test_cmd_with_regexp(...)
      end
      lib.stream.new = function(...)
        calls.stream = calls.stream + 1
        return orig_stream_new(...)
      end
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = {},
        env = { FOO = "bar" },
      })
      local dir_path = vim.fn.getcwd() .. "/tests/go/internal/singletest"
      local file_path = dir_path .. "/singletest_test.go"
      local pos_id = file_path .. "::TestOne"
      local fake_tree = {
        data = function()
          return {
            id = pos_id,
            type = "test",
            path = file_path,
          }
        end,
      }

      -- Act
      local spec = adapter.build_spec({
        tree = fake_tree,
        strategy = "dap",
      })

      -- Assert
      assert.is_true(spec.context.is_dap_active)
      assert.are_equal(pos_id, spec.context.pos_id)
      assert.are_equal(dir_path, spec.cwd)
      assert.are_same({ FOO = "bar" }, spec.env)
      assert.are_same({ "-test.run", "^TestOne$" }, spec.strategy.args)
      assert.are_same({ golist = 0, test_cmd = 0, stream = 0 }, calls)
      assert.is_nil(spec.command)
      assert.is_nil(spec.stream)
    end
  )

  it(
    "skips test command and stream setup when debugging a test file",
    function()
      -- Arrange
      local calls = { golist = 0, test_cmd = 0, stream = 0 }
      lib.cmd.golist_data = function(...)
        calls.golist = calls.golist + 1
        return orig_golist_data(...)
      end
      lib.cmd.test_command_in_package_with_regexp = function(...)
        calls.test_cmd = calls.test_cmd + 1
        return orig_test_cmd_with_regexp(...)
      end
      lib.cmd.test_command_in_package = function(...)
        calls.test_cmd = calls.test_cmd + 1
        return orig_test_cmd_in_package(...)
      end
      lib.stream.new = function(...)
        calls.stream = calls.stream + 1
        return orig_stream_new(...)
      end
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = {},
        env = { FOO = "bar" },
      })
      local dir_path = vim.fn.getcwd() .. "/tests/go/internal/singletest"
      local file_path = dir_path .. "/singletest_test.go"
      local fake_tree = {
        data = function()
          return {
            id = file_path,
            type = "file",
            path = file_path,
          }
        end,
        children = function()
          return {
            {
              data = function()
                return {
                  id = file_path .. "::TestOne",
                  type = "test",
                  path = file_path,
                }
              end,
            },
          }
        end,
      }

      -- Act
      local spec = adapter.build_spec({
        tree = fake_tree,
        strategy = "dap",
      })

      -- Assert
      assert.is_true(spec.context.is_dap_active)
      assert.are_equal(file_path, spec.context.pos_id)
      assert.are_equal(dir_path, spec.cwd)
      assert.are_same({ FOO = "bar" }, spec.env)
      assert.are_same(
        { "-test.run", "^(^TestOne$|^TestTwo$|^TestThree$)$" },
        spec.strategy.args
      )
      assert.are_same({ golist = 0, test_cmd = 0, stream = 0 }, calls)
      assert.is_nil(spec.command)
      assert.is_nil(spec.stream)
    end
  )

  it(
    "does not fail DAP when go_test_args has -race and CGO_ENABLED=0",
    function()
      -- Arrange
      local orig_cgo = vim.env.CGO_ENABLED
      vim.env.CGO_ENABLED = "0"
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = {},
        go_test_args = { "-v", "-race" },
      })
      local file_path = vim.fn.getcwd()
        .. "/tests/go/internal/singletest/singletest_test.go"
      local pos_id = file_path .. "::TestOne"
      local fake_tree = {
        data = function()
          return {
            id = pos_id,
            type = "test",
            path = file_path,
          }
        end,
      }

      -- Act
      local ok, result = pcall(adapter.build_spec, {
        tree = fake_tree,
        strategy = "dap",
      })
      vim.env.CGO_ENABLED = orig_cgo

      -- Assert
      assert.is_true(ok)
      assert.is_true(result.context.is_dap_active)
      assert.is_nil(result.command)
      assert.is_nil(result.stream)
    end
  )

  it(
    "does not invoke function-form env when file-level DAP validation fails",
    function()
      -- Arrange
      local env_calls = 0
      options.setup({
        dap_mode = "dap-go",
        dap_go_opts = {},
        env = function()
          env_calls = env_calls + 1
          return { FOO = "bar" }
        end,
      })
      local file_path = vim.fn.getcwd()
        .. "/tests/go/internal/notests/notest.go"
      local fake_tree = {
        data = function()
          return {
            id = file_path,
            type = "file",
            path = file_path,
          }
        end,
        children = function()
          return {
            {
              data = function()
                return {
                  id = file_path .. "::SuiteMethod",
                  type = "test",
                  path = file_path,
                }
              end,
            },
          }
        end,
      }

      -- Act
      local ok = pcall(adapter.build_spec, {
        tree = fake_tree,
        strategy = "dap",
      })

      -- Assert
      assert.is_false(ok)
      assert.are_equal(0, env_calls)
    end
  )

  it("evaluates function-form dap_mode only once per debug run", function()
    -- Arrange
    local calls = 0
    options.setup({
      dap_mode = function()
        calls = calls + 1
        return "dap-go"
      end,
      dap_go_opts = {},
    })
    local file_path = vim.fn.getcwd()
      .. "/tests/go/internal/singletest/singletest_test.go"
    local pos_id = file_path .. "::TestOne"
    local fake_tree = {
      data = function()
        return {
          id = pos_id,
          type = "test",
          path = file_path,
        }
      end,
    }

    -- Act
    adapter.build_spec({
      tree = fake_tree,
      strategy = "dap",
    })

    -- Assert
    assert.are_equal(1, calls)
  end)

  it(
    "blocks a second DAP build_spec while the first run is still pending",
    function()
      -- Arrange
      local file_path = vim.fn.getcwd()
        .. "/tests/go/internal/singletest/singletest_test.go"
      local fake_tree = {
        data = function()
          return {
            id = file_path .. "::TestOne",
            type = "test",
            path = file_path,
          }
        end,
      }

      -- Act
      local first_spec = adapter.build_spec({
        tree = fake_tree,
        strategy = "dap",
      })
      local second_ok, second_err = pcall(adapter.build_spec, {
        tree = fake_tree,
        strategy = "dap",
      })
      first_spec.strategy.after()
      local third_ok = pcall(adapter.build_spec, {
        tree = fake_tree,
        strategy = "dap",
      })

      -- Assert
      assert.is_false(second_ok)
      assert.is_truthy(
        tostring(second_err):find(
          "A debug run is already starting; wait for it or try again in a few seconds.",
          1,
          true
        )
      )
      assert.is_true(third_ok)
    end
  )

  it("clears pending guard if before hook throws", function()
    -- Arrange
    package.loaded["dap"].adapters.go = nil
    package.loaded["dap-go"] = {
      setup = function()
        error("dap-go setup boom")
      end,
    }
    local file_path = vim.fn.getcwd()
      .. "/tests/go/internal/singletest/singletest_test.go"
    local fake_tree = {
      data = function()
        return {
          id = file_path .. "::TestOne",
          type = "test",
          path = file_path,
        }
      end,
    }
    local spec = adapter.build_spec({
      tree = fake_tree,
      strategy = "dap",
    })

    -- Act
    local before_ok, before_err = pcall(spec.strategy.before)
    local next_ok = pcall(adapter.build_spec, {
      tree = fake_tree,
      strategy = "dap",
    })

    -- Assert
    assert.is_false(before_ok)
    assert.is_truthy(tostring(before_err):find("dap-go setup boom", 1, true))
    assert.is_true(next_ok)
  end)

  it("does not leak pending guard when function-form env throws", function()
    -- Arrange
    options.setup({
      dap_mode = "dap-go",
      dap_go_opts = {},
      env = function()
        error("env boom")
      end,
    })
    local file_path = vim.fn.getcwd()
      .. "/tests/go/internal/singletest/singletest_test.go"
    local fake_tree = {
      data = function()
        return {
          id = file_path .. "::TestOne",
          type = "test",
          path = file_path,
        }
      end,
    }

    -- Act
    local first_ok, first_err = pcall(adapter.build_spec, {
      tree = fake_tree,
      strategy = "dap",
    })
    options.setup({ dap_mode = "dap-go", dap_go_opts = {}, env = {} })
    local second_ok = pcall(adapter.build_spec, {
      tree = fake_tree,
      strategy = "dap",
    })

    -- Assert
    assert.is_false(first_ok)
    assert.is_truthy(tostring(first_err):find("env boom", 1, true))
    assert.is_true(second_ok)
  end)

  it("auto-clears pending guard after fallback timeout", function()
    -- Arrange
    local cfg = dap.get_dap_config("/pkg/a", "^TestA$")

    -- Act
    dap.mark_run_pending(cfg, 20)
    local blocked_ok = pcall(dap.get_dap_config, "/pkg/a", "^TestA$")
    local cleared = vim.wait(500, function()
      return pcall(dap.get_dap_config, "/pkg/a", "^TestA$")
    end, 10)

    -- Assert
    assert.is_false(blocked_ok)
    assert.is_true(cleared)
  end)
end)
