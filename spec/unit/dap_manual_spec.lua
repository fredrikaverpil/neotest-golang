local dap = require("neotest-golang.features.dap.dap_manual")
local options = require("neotest-golang.options")

describe("manual DAP configuration", function()
  it(
    "uses a fresh table for each run without mutating the user configuration",
    function()
      local config = { type = "go", args = { "-test.v" } }
      options.setup({ dap_mode = "manual", dap_manual_config = config })
      local a = dap.get_dap_config("/one", "^TestA$")
      dap.setup_debugging("/one")
      local b = dap.get_dap_config("/two", "^TestB$")
      dap.setup_debugging("/two")
      local all = dap.get_dap_config("/three", nil)
      dap.setup_debugging("/three")
      assert.are.same({ "-test.v", "-test.run", "^TestA$" }, a.args)
      assert.are.same({ "-test.v", "-test.run", "^TestB$" }, b.args)
      assert.are.same({ "-test.v" }, all.args)
      assert.are.same({ type = "go", args = { "-test.v" } }, config)
      assert.are.equal("/one", a.cwd)
      assert.are.equal("/two", b.cwd)
      assert.are.equal("/three", all.cwd)
    end
  )

  it("sets cwd and program on a function-provided configuration", function()
    local config = { type = "go", args = { "-test.v" } }
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        return config
      end,
    })
    local result = dap.get_dap_config("/package", "^TestA$")
    dap.setup_debugging("/package")
    assert.are.equal("/package", result.cwd)
    assert.are.equal("/package", result.program)
    assert.are.same({ "-test.v", "-test.run", "^TestA$" }, result.args)
    assert.are.same({ type = "go", args = { "-test.v" } }, config)
  end)

  it("keeps cwd when the configuration function returns a new table", function()
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        return { type = "go" }
      end,
    })
    local result = dap.get_dap_config("/package", nil)
    dap.setup_debugging("/package")
    assert.are.equal("/package", result.cwd)
    assert.are.equal("/package", result.program)
    assert.is_nil(result.args)
  end)

  it("preserves non-table values and metatable defaults", function()
    local dynamic = function()
      return "value"
    end
    local config = setmetatable(
      { args = { "-test.v" }, stream = io.stdout, dynamic = dynamic },
      {
        __index = { type = "go" },
      }
    )
    options.setup({
      dap_mode = "manual",
      dap_manual_config = function()
        return config
      end,
    })
    local result = dap.get_dap_config("/package", "^TestA$")
    assert.are.equal("go", result.type)
    assert.are.equal(io.stdout, result.stream)
    assert.are.equal(dynamic, result.dynamic)
    assert.are.same({ "-test.v" }, config.args)
    assert.are.same({ "-test.v", "-test.run", "^TestA$" }, result.args)
  end)
end)
