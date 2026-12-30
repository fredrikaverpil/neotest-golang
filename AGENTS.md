# AGENTS.md

This file provides guidance when working with code in this repository.

## Project Overview

This is `neotest-golang`, a [Neotest](https://github.com/nvim-neotest/neotest)
adapter for running Go tests in Neovim. The project is written primarily in Lua
and follows the Neotest adapter interface to integrate Go testing capabilities
into Neovim.

## Core Architecture

The adapter follows the Neotest interface with these key components:

- **`lua/neotest-golang/init.lua`** - Main entry point implementing the Neotest
  adapter interface
- **`lua/neotest-golang/query.lua`** - AST parsing and test discovery using
  treesitter
- **`lua/neotest-golang/runspec/`** - Command builders for different test
  scenarios (dir, file, namespace, test)
- **`lua/neotest-golang/process.lua`** - Test result processing and output
  parsing
- **`lua/neotest-golang/lib/`** - Core utilities and helpers
- **`lua/neotest-golang/features/`** - Advanced features like DAP debugging and
  testify suite support

The adapter follows the
[Neotest adapter interface](https://github.com/nvim-neotest/neotest/blob/master/lua/neotest/adapters/interface.lua)
and handles:

- Test discovery via treesitter AST parsing
- Command generation for various test scopes (directory, file, individual tests)
- Result processing from `go test` and `gotestsum` output
- Integration with DAP for debugging
- Rudimental support for testify test suites (although provided via a "hack")

## Development Commands

### Tasks

Tasks are defined in `mise.toml` and run with [mise](https://mise.jdx.dev).
List them with `mise tasks`; run everything with `mise run`.

### Testing

- **Run all tests**: `mise run test` (stable Neovim) or
  `mise run nvim:test:nightly`
- **Run specific test file**: `mise run test spec/unit/file_spec.lua`

Each run wipes `.tests/<version>/` for a clean state; see `spec/run.lua`.

### Linting and Formatting

- **Lint and fix Markdown**: `mise run md:lint` (uses rumdl)
- **Format Lua code**: `mise run lua:format` (uses stylua)
- **Format tree-sitter queries**: `mise run query:format` (uses ts_query_ls)
- **Lint tree-sitter queries**: `mise run query:lint` (uses ts_query_ls)
- **Fix Go test fixtures**: `mise run go:fix` (uses go fix)
- **Format Go test fixtures**: `mise run go:format` (uses golangci-lint)
- **Check Go test fixtures for vulnerabilities**: `mise run go:vulncheck`
- **Audit GitHub Actions workflows**: `mise run actions:lint` (uses zizmor)

### Documentation

- **Build docs**: `mise run docs:build` (uses zensical)
- **Serve docs locally**: `mise run docs:serve`

## Test Framework

Uses Plenary for Lua testing with neotest-plenary. See `docs/test.md` for
testing documentation.

### Test Structure

- Test specs in `spec/` directory
- Unit tests in `spec/unit/` - test specific Lua functions with various input
  permutations
- Integration tests in `spec/integration/` - end-to-end validation executing
  actual Go tests
- Bootstrap configuration in `spec/bootstrap.lua` - sets up clean test
  environment
- Minimal init for testing in `spec/minimal_init.lua` - provides isolated
  environment per test

Test files use the `*_spec.lua` naming convention.

### Test Execution Flow

When running `mise run test`, Neovim launches headlessly and:

1. Bootstrap script resets runtime path and installs required plugins
2. PlenaryBustedDirectory discovers and runs all `*_spec.lua` files
3. Each test gets a fresh Neovim instance using minimal init
4. Integration tests use `spec/helpers/integration.lua` to run actual Go tests

### Writing Tests

- Guidelines and best practices are described in `docs/test.md`
- **Unit tests**: Test specific Lua function capabilities in small scope
- **Integration tests**: Add Go test files in `tests/go/internal/` and
  corresponding Lua specs
- Use `integration.execute_adapter_direct()` to test different position types
  (dir, file, test)
- Always use `gotestsum` as runner to prevent JSON parsing issues
- Follow Arrange, Act, Assert (AAA) pattern
- Assert on full test results using `vim.inspect` for easier debugging

## Configuration Files

- **`.lazy.lua`** - Local development configuration for lazy.nvim
- **`stylua.toml`** - Code formatting rules for Lua
- **`.tsqueryrc.json`** - Tree-sitter query language server configuration
- **`.golangci.yml`** - Linting configuration for Go test fixtures
- **`mise.toml`** - Tools and tasks (uses [mise](https://mise.jdx.dev))

## Key Patterns

1. **Position Types**: The adapter handles 4 position types from Neotest:
   - `dir` - Directory of tests
   - `file` - Single test file
   - `namespace` - Group of tests (not used by this adapter)
   - `test` - Individual test function

2. **Runspec Strategy**: Each position type has its own runspec builder in
   `lua/neotest-golang/runspec/`

3. **Streaming Support**: Recent additions include streaming strategy support
   for live test output

4. **Error Handling**: Logging through `lua/neotest-golang/logging.lua`

## Dependencies

- **Lua**: uga-rosa/utf8.nvim for UTF-8 handling
- **Go**: Uses `go test` and optionally `gotestsum` for enhanced output
- **Python**: zensical for documentation (development only)

## File Structure Conventions

- Core adapter logic in `lua/neotest-golang/`
- Features and extensions in `lua/neotest-golang/features/`
- Library utilities in `lua/neotest-golang/lib/`
- Tree-sitter queries in `lua/neotest-golang/queries/go/` and
  `lua/neotest-golang/features/testify/queries/go/`
- Test specifications in `spec/`
- Go test fixtures in `tests/go/`
