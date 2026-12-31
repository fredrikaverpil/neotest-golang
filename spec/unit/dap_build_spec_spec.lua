local _ = require("plenary")
local adapter = require("neotest-golang")
local options = require("neotest-golang.options")

describe("DAP build_spec", function()
  local orig_dap
  local orig_dap_go

  before_each(function()
    orig_dap = package.loaded["dap"]
    orig_dap_go = package.loaded["dap-go"]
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
    options.set({ dap_mode = "dap-go", dap_go_opts = {} })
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
end)
