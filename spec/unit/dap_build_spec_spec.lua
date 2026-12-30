local _ = require("plenary")
local adapter = require("neotest-golang")

describe("DAP build_spec unsupported positions", function()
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
end)
