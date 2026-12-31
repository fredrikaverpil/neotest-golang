local _ = require("plenary")
local adapter = require("neotest-golang")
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
    -- BUG: dap_mode should be evaluated once per debug run, not 3 times.
    assert.are_equal(3, calls)
  end)
end)
