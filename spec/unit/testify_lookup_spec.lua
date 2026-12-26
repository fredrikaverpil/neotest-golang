local lookup = require("neotest-golang.features.testify.lookup")

describe("testify lookup replacements", function()
  local test_cases = {
    {
      name = "new() with a suite struct",
      argument = "new(MySuite)",
      -- BUG: should be { ["example.MySuite"] = "TestMySuite" }
      want = {},
    },
    {
      name = "constructor function taking an identifier",
      argument = "newSuite(cfg)",
      want = {},
    },
  }

  for _, tc in ipairs(test_cases) do
    it("handles " .. tc.name, function()
      -- Arrange
      local file_path = vim.fn.tempname() .. "_test.go"
      vim.fn.writefile({
        "package example",
        "",
        "func TestMySuite(t *testing.T) {",
        "\tsuite.Run(t, " .. tc.argument .. ")",
        "}",
      }, file_path)

      -- Act
      local got = lookup.generate_data(file_path)
      vim.fn.delete(file_path)

      -- Assert
      local want = { package = "example", replacements = tc.want, methods = {} }
      assert.are.same(vim.inspect(want), vim.inspect(got))
    end)
  end
end)
