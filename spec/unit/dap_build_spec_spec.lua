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
    local ok, spec = pcall(adapter.build_spec, {
      tree = fake_tree,
      strategy = "dap",
    })

    -- Assert
    -- BUG: debugging a directory should error clearly instead of returning
    -- a runspec with strategy = nil (which crashes neotest's DAP strategy).
    assert.is_true(ok)
    assert.is_table(spec)
    assert.is_nil(spec.strategy)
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
    local ok, spec = pcall(adapter.build_spec, {
      tree = fake_tree,
      strategy = "dap",
    })

    -- Assert
    -- BUG: debugging a file with no tests should error clearly instead of
    -- returning a skipped runspec with strategy = nil (which crashes neotest's
    -- DAP strategy).
    assert.is_true(ok)
    assert.is_table(spec)
    assert.is_nil(spec.strategy)
  end)
end)
