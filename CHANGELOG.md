# Changelog

## [2.10.1](https://github.com/fredrikaverpil/neotest-golang/compare/v2.10.0...v2.10.1) (2027-01-02)


### Bug Fixes

* **dap:** branch early to DAP and fix stream cache drain ([#625](https://github.com/fredrikaverpil/neotest-golang/issues/625)) ([3d0c29c](https://github.com/fredrikaverpil/neotest-golang/commit/3d0c29c3618fd8ccdcb26b627904b6ef8d936c1f))
* **dap:** error clearly when debugging unsupported positions ([#621](https://github.com/fredrikaverpil/neotest-golang/issues/621)) ([ee2f6f1](https://github.com/fredrikaverpil/neotest-golang/commit/ee2f6f12084da14dbc561fd5ecf4d8f6634b4b4c))
* **dap:** isolate manual configuration for each debug run ([#606](https://github.com/fredrikaverpil/neotest-golang/issues/606)) ([00fb1dd](https://github.com/fredrikaverpil/neotest-golang/commit/00fb1dd00731df3c1332e396d901a13ead44361d))
* **dap:** preserve DAP output in Adapter.results ([#622](https://github.com/fredrikaverpil/neotest-golang/issues/622)) ([7dc02d2](https://github.com/fredrikaverpil/neotest-golang/commit/7dc02d25dadac336f8b20d64d75885368f1d1cf4))
* **dap:** prevent duplicate dap.configurations.go entries ([#617](https://github.com/fredrikaverpil/neotest-golang/issues/617)) ([5bc63ad](https://github.com/fredrikaverpil/neotest-golang/commit/5bc63ade520fead7c6f78f370ff874280efe3474))
* **dap:** reset dap-go via dap_config.after instead of event_terminated ([#616](https://github.com/fredrikaverpil/neotest-golang/issues/616)) ([a0b8785](https://github.com/fredrikaverpil/neotest-golang/commit/a0b8785df1bd82252184d40679eaed8fb0bc8944))
* **dap:** resolve and copy dap_go_opts in dap_go ([#615](https://github.com/fredrikaverpil/neotest-golang/issues/615)) ([8bbc5ba](https://github.com/fredrikaverpil/neotest-golang/commit/8bbc5ba0cbe5ae778ec4178869dc9f82de6cf57d))
* **dap:** resolve function-form dap_go_opts once per debug run ([#619](https://github.com/fredrikaverpil/neotest-golang/issues/619)) ([cff0239](https://github.com/fredrikaverpil/neotest-golang/commit/cff023965ecef8c43efa69067faa1b7dea50ae69))
* **dap:** scope launch defaults and remove session counter ([#629](https://github.com/fredrikaverpil/neotest-golang/issues/629)) ([64d5c7d](https://github.com/fredrikaverpil/neotest-golang/commit/64d5c7d8e9e37f3015f9b7b79f1227c6234d1384))
* **dap:** use dlvCwd and manage dap-go adapter in before/after hooks ([#623](https://github.com/fredrikaverpil/neotest-golang/issues/623)) ([dfab007](https://github.com/fredrikaverpil/neotest-golang/commit/dfab0075eb5f871493f79c57c32e6717fde68152))
* **dap:** use unique session name per debug run ([#620](https://github.com/fredrikaverpil/neotest-golang/issues/620)) ([38cc499](https://github.com/fredrikaverpil/neotest-golang/commit/38cc49905739acced87b326db904b7f7572bbf5d))
* **dap:** validate and harden manual DAP configuration ([#624](https://github.com/fredrikaverpil/neotest-golang/issues/624)) ([b744ce2](https://github.com/fredrikaverpil/neotest-golang/commit/b744ce2f4a16a76c111d2d7d007889de7dc97cb5))
* **health:** fix sanitize_output and DAP health checks ([#627](https://github.com/fredrikaverpil/neotest-golang/issues/627)) ([ff07650](https://github.com/fredrikaverpil/neotest-golang/commit/ff0765027842b25d05a9181ffced27f27f1f1553))
* **rumdl:** disable MD076 list item spacing ([#604](https://github.com/fredrikaverpil/neotest-golang/issues/604)) ([ba0cbf8](https://github.com/fredrikaverpil/neotest-golang/commit/ba0cbf865bdcc49300a84e43632b11d017b2349e))
* **testify:** find suites with the new Go parser ([#605](https://github.com/fredrikaverpil/neotest-golang/issues/605)) ([3dc522f](https://github.com/fredrikaverpil/neotest-golang/commit/3dc522f0ad53eb1e887408722a85c40bd8223f1a))

## [2.10.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.9.0...v2.10.0) (2026-08-06)


### Features

* disable adapter when go is not on PATH ([#592](https://github.com/fredrikaverpil/neotest-golang/issues/592)) ([272cc53](https://github.com/fredrikaverpil/neotest-golang/commit/272cc5327fd5311ebf5c9fd8e046b606441443ab))


### Bug Fixes

* **file:** use vim.uv for test output I/O ([#572](https://github.com/fredrikaverpil/neotest-golang/issues/572)) ([652a3fe](https://github.com/fredrikaverpil/neotest-golang/commit/652a3fee7f6dd00c841f7362621edc39ec153a13))
* **find:** strip trailing separator from discovered root ([#591](https://github.com/fredrikaverpil/neotest-golang/issues/591)) ([ac2949f](https://github.com/fredrikaverpil/neotest-golang/commit/ac2949f5e24872e220013a625ffb2978026d3824))
* **goenv:** handle an undeterminable go env explicitly ([#595](https://github.com/fredrikaverpil/neotest-golang/issues/595)) ([d589d7a](https://github.com/fredrikaverpil/neotest-golang/commit/d589d7ac6cc9dfd2b8f4429060a4265e5b7229c6))
* **health:** report a configured but missing gotestsum runner ([#594](https://github.com/fredrikaverpil/neotest-golang/issues/594)) ([cd02ab9](https://github.com/fredrikaverpil/neotest-golang/commit/cd02ab91935a2995456a4bb87fc0336ce45afc27))
* **lib:** bail on failed `get_go_env_async` call ([#587](https://github.com/fredrikaverpil/neotest-golang/issues/587)) ([bc1c6c5](https://github.com/fredrikaverpil/neotest-golang/commit/bc1c6c520bf1cade11645bb8391ec911fe128423))
* **results:** skip result parsing for files without tests ([#575](https://github.com/fredrikaverpil/neotest-golang/issues/575)) ([542cbaf](https://github.com/fredrikaverpil/neotest-golang/commit/542cbaf37f1233a2723ccd64ce8ed7e3acbd192b))
* use vim.fn.expand for home path ([#580](https://github.com/fredrikaverpil/neotest-golang/issues/580)) ([26c3d99](https://github.com/fredrikaverpil/neotest-golang/commit/26c3d99107e3e2b4ba01ae734bbe22f28c917569)), closes [#579](https://github.com/fredrikaverpil/neotest-golang/issues/579)


### Performance Improvements

* check test file suffix before the go env lookup ([#593](https://github.com/fredrikaverpil/neotest-golang/issues/593)) ([c61cfdd](https://github.com/fredrikaverpil/neotest-golang/commit/c61cfdd781b940ea57807694c65b1bb2586d91cf))

## [2.9.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.8.0...v2.9.0) (2026-05-19)


### Features

* improve testify support ([#563](https://github.com/fredrikaverpil/neotest-golang/issues/563)) ([74a8b11](https://github.com/fredrikaverpil/neotest-golang/commit/74a8b11c31bd062979289bd133719d0ebd22ff5b))


### Bug Fixes

* **health:** use `go env` to resolve CGO_ENABLED value ([#567](https://github.com/fredrikaverpil/neotest-golang/issues/567)) ([0144c97](https://github.com/fredrikaverpil/neotest-golang/commit/0144c9794f32725770c5347fd4b3e1e8d5a0d3e2))

## [2.8.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.7.2...v2.8.0) (2026-04-06)


### Features

* validate struct field name in unkeyed table test discovery ([#561](https://github.com/fredrikaverpil/neotest-golang/issues/561)) ([d278e8a](https://github.com/fredrikaverpil/neotest-golang/commit/d278e8a4da2259d7aab36e77453bd88e3e003525))


### Bug Fixes

* only load nvim-treesitter if available ([#559](https://github.com/fredrikaverpil/neotest-golang/issues/559)) ([e0ebd0a](https://github.com/fredrikaverpil/neotest-golang/commit/e0ebd0aca6a84c569d7cfb235a1e863c2688e11d))

## [2.7.2](https://github.com/fredrikaverpil/neotest-golang/compare/v2.7.1...v2.7.2) (2026-01-24)

### Bug Fixes

- **testdetection:** do not create new root in submodules
  ([#531](https://github.com/fredrikaverpil/neotest-golang/issues/531))
  ([4d562c4](https://github.com/fredrikaverpil/neotest-golang/commit/4d562c44cc6efe7611b3f3148cd2681b0088e36c))

## [2.7.1](https://github.com/fredrikaverpil/neotest-golang/compare/v2.7.0...v2.7.1) (2026-01-02)

### Bug Fixes

- **dap:** remove nvim-dap workaround for restarting dlv
  ([#524](https://github.com/fredrikaverpil/neotest-golang/issues/524))
  ([604cc9a](https://github.com/fredrikaverpil/neotest-golang/commit/604cc9a95b1975943a34a8a89d5d676616b400e7))

## [2.7.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.6.0...v2.7.0) (2025-12-29)

### Features

- **docs:** mkdocs -&gt; zensical
  ([#519](https://github.com/fredrikaverpil/neotest-golang/issues/519))
  ([3312276](https://github.com/fredrikaverpil/neotest-golang/commit/33122765061db725c67aa7b31fb0afd1a06cfd54))
- pattern matching based filtering
  ([#514](https://github.com/fredrikaverpil/neotest-golang/issues/514))
  ([5dc7644](https://github.com/fredrikaverpil/neotest-golang/commit/5dc76446fbfd67ac637565f5af41aff6db1835c1))
- test discovery cache
  ([#516](https://github.com/fredrikaverpil/neotest-golang/issues/516))
  ([71f7335](https://github.com/fredrikaverpil/neotest-golang/commit/71f7335e32e98643d8652699ab045697356b99fb))

### Bug Fixes

- **dap:** restart by disabling delve's native restart capability
  ([#517](https://github.com/fredrikaverpil/neotest-golang/issues/517))
  ([9cd3cb8](https://github.com/fredrikaverpil/neotest-golang/commit/9cd3cb85a2d3a1331c6e8d33c21077f22df3b927))
- ignore $GOPATH/$GOROOT, unless part of cwd
  ([#513](https://github.com/fredrikaverpil/neotest-golang/issues/513))
  ([97bf34a](https://github.com/fredrikaverpil/neotest-golang/commit/97bf34a811806166b62494b40bbd4959c221647f))

## [2.6.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.5.1...v2.6.0) (2025-12-11)

### Features

- support example tests
  ([#508](https://github.com/fredrikaverpil/neotest-golang/issues/508))
  ([2abf503](https://github.com/fredrikaverpil/neotest-golang/commit/2abf5031aefc56de0a00aa0df9f8b3b40b409283))

## [2.5.1](https://github.com/fredrikaverpil/neotest-golang/compare/v2.5.0...v2.5.1) (2025-11-03)

### Bug Fixes

- also search go.mod downwards, return nil if no go.mod found
  ([#499](https://github.com/fredrikaverpil/neotest-golang/issues/499))
  ([0e85149](https://github.com/fredrikaverpil/neotest-golang/commit/0e8514999ffff8055f2152a05d12cb6741606741))

## [2.5.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.4.0...v2.5.0) (2025-10-30)

### Features

- filter_dirs option
  ([#487](https://github.com/fredrikaverpil/neotest-golang/issues/487))
  ([d03e6bb](https://github.com/fredrikaverpil/neotest-golang/commit/d03e6bbfcc101e204954e0237340f42e464383ec))

### Bug Fixes

- search for go.work or go.mod upwards to decide root dir
  ([#490](https://github.com/fredrikaverpil/neotest-golang/issues/490))
  ([3f40cd5](https://github.com/fredrikaverpil/neotest-golang/commit/3f40cd5bd2299ba0534e09706bdfe42aa74cba67))

## [2.4.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.3.0...v2.4.0) (2025-10-20)

### Features

- **testify:** use flat test structure
  ([#483](https://github.com/fredrikaverpil/neotest-golang/issues/483))
  ([4664e7d](https://github.com/fredrikaverpil/neotest-golang/commit/4664e7d3b1cb5a3b915b3840651dc6f54c8565ac))

## [2.3.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.2.0...v2.3.0) (2025-10-15)

### Features

- **logging:** add source offset
  ([#474](https://github.com/fredrikaverpil/neotest-golang/issues/474))
  ([e207f66](https://github.com/fredrikaverpil/neotest-golang/commit/e207f660292cd0e899bd021b74422de9139f2825))

### Bug Fixes

- **logging:** source_offset should be set to 1
  ([#476](https://github.com/fredrikaverpil/neotest-golang/issues/476))
  ([c3b870e](https://github.com/fredrikaverpil/neotest-golang/commit/c3b870e592893c0f31f221864ceacc99868b2396))
- show options in debug log
  ([#477](https://github.com/fredrikaverpil/neotest-golang/issues/477))
  ([bf0b6ce](https://github.com/fredrikaverpil/neotest-golang/commit/bf0b6ce1f2b3bea8c2dd44278c5274b53ebe4a99))
- **testify:** method name matching did not consider underscores
  ([#479](https://github.com/fredrikaverpil/neotest-golang/issues/479))
  ([dcfa00a](https://github.com/fredrikaverpil/neotest-golang/commit/dcfa00a661a3941e5ebd7153f691032515aa2470))

## [2.2.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.1.3...v2.2.0) (2025-10-11)

### Features

- **testify:** show error message (when available)
  ([#472](https://github.com/fredrikaverpil/neotest-golang/issues/472))
  ([a3ee861](https://github.com/fredrikaverpil/neotest-golang/commit/a3ee8613d8071029759f5464e0157e4483eb45dd))

## [2.1.3](https://github.com/fredrikaverpil/neotest-golang/compare/v2.1.2...v2.1.3) (2025-10-05)

### Bug Fixes

- false-positive for duplicate test names
  ([#461](https://github.com/fredrikaverpil/neotest-golang/issues/461))
  ([6da8bee](https://github.com/fredrikaverpil/neotest-golang/commit/6da8bee7a8049957d18f3e50186cb95320f237d5))
- status/output for dirs (packages) were wrongly populated
  ([#457](https://github.com/fredrikaverpil/neotest-golang/issues/457))
  ([89b781a](https://github.com/fredrikaverpil/neotest-golang/commit/89b781a133ffcd2ad0e577d8136de50356d9625b))
- testify assertion detection
  ([#447](https://github.com/fredrikaverpil/neotest-golang/issues/447))
  ([beb468c](https://github.com/fredrikaverpil/neotest-golang/commit/beb468cdb0549e1125b5eafd351035214b9fed3a))

## [2.1.2](https://github.com/fredrikaverpil/neotest-golang/compare/v2.1.1...v2.1.2) (2025-10-02)

### Bug Fixes

- **testify:** restore v1.15.1 behavior (perf, subtests)
  ([#448](https://github.com/fredrikaverpil/neotest-golang/issues/448))
  ([619981e](https://github.com/fredrikaverpil/neotest-golang/commit/619981e7028e1ec575ce66ac520abcbda9554293))

## [2.1.1](https://github.com/fredrikaverpil/neotest-golang/compare/v2.1.0...v2.1.1) (2025-09-27)

### Bug Fixes

- warn rather than error
  ([#442](https://github.com/fredrikaverpil/neotest-golang/issues/442))
  ([5ac935e](https://github.com/fredrikaverpil/neotest-golang/commit/5ac935efdb3f62f13da068e82953d2a5d6b7e3d8))

## [2.1.0](https://github.com/fredrikaverpil/neotest-golang/compare/v2.0.0...v2.1.0) (2025-09-27)

### Features

- early validation for -race flag CGO requirements
  ([#435](https://github.com/fredrikaverpil/neotest-golang/issues/435))
  ([096d363](https://github.com/fredrikaverpil/neotest-golang/commit/096d363505cecca37aeeb12245d22039817e9ade))
- move treesitter queries to scm files
  ([#437](https://github.com/fredrikaverpil/neotest-golang/issues/437))
  ([8a4a1de](https://github.com/fredrikaverpil/neotest-golang/commit/8a4a1dee307eafe553241f8b5f3337151678394e))
- table tests with inline composite literal and field access
  ([#431](https://github.com/fredrikaverpil/neotest-golang/issues/431))
  ([e387947](https://github.com/fredrikaverpil/neotest-golang/commit/e387947d2d6d11512decff238ed2c0ae1b039bb2))

### Bug Fixes

- over-engineered mapping
  ([#425](https://github.com/fredrikaverpil/neotest-golang/issues/425))
  ([2aaf654](https://github.com/fredrikaverpil/neotest-golang/commit/2aaf654d99b12f9fbdd035f3c0d40a2efe56df67))
- position lookup should contain sub-test entries
  ([#430](https://github.com/fredrikaverpil/neotest-golang/issues/430))
  ([6ce59c6](https://github.com/fredrikaverpil/neotest-golang/commit/6ce59c6efb669211c71b64c71a5b0056de18cf34))
- structured logging
  ([#429](https://github.com/fredrikaverpil/neotest-golang/issues/429))
  ([389a8d9](https://github.com/fredrikaverpil/neotest-golang/commit/389a8d920f303dbb0b30ff3d05abff438d9b23f9))
- subtests appearing twice in some cases
  ([#436](https://github.com/fredrikaverpil/neotest-golang/issues/436))
  ([0fc8254](https://github.com/fredrikaverpil/neotest-golang/commit/0fc8254061abbad7be87e61ecf9154ca9a36e42f))
- version detection on windows
  ([#432](https://github.com/fredrikaverpil/neotest-golang/issues/432))
  ([970a6b0](https://github.com/fredrikaverpil/neotest-golang/commit/970a6b0d21af47d95057b9344771be0243869545))
- vim.fs.normalize -&gt; lib.path.normalize_path
  ([#438](https://github.com/fredrikaverpil/neotest-golang/issues/438))
  ([8c1f32b](https://github.com/fredrikaverpil/neotest-golang/commit/8c1f32b6eceb34be6f8c261bcdf7a236982d820e))
- windows support
  ([#422](https://github.com/fredrikaverpil/neotest-golang/issues/422))
  ([493e9fa](https://github.com/fredrikaverpil/neotest-golang/commit/493e9faabb5d3da713bd98761783f32b8b783404))

## [2.0.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.15.1...v2.0.0) (2025-09-22)

### ⚠ BREAKING CHANGES

- support latest go parser / nvim-treesitter main branch
  ([#387](https://github.com/fredrikaverpil/neotest-golang/issues/387))

### Features

- support latest go parser / nvim-treesitter main branch
  ([#387](https://github.com/fredrikaverpil/neotest-golang/issues/387))
  ([bf7b047](https://github.com/fredrikaverpil/neotest-golang/commit/bf7b047183b011a3abc2915b6dce091ed36fb33e))

### 🌱 v1 → v2 migration guide

- If using nvim-treesitter, switch to its `main` branch and run `:TSUpdate go`.
- For context, see the
  [updated installation docs](https://fredrikaverpil.github.io/neotest-golang/install/).

## [1.15.1](https://github.com/fredrikaverpil/neotest-golang/compare/v1.15.0...v1.15.1) (2025-09-22)

### Bug Fixes

- **bootstrap:** add missing check for nio
  ([#402](https://github.com/fredrikaverpil/neotest-golang/issues/402))
  ([3c0e1c7](https://github.com/fredrikaverpil/neotest-golang/commit/3c0e1c7d56fac0e081f77e0ba834cbdff825d654))
- disable goreleaser
  ([#392](https://github.com/fredrikaverpil/neotest-golang/issues/392))
  ([1454f2a](https://github.com/fredrikaverpil/neotest-golang/commit/1454f2a8a4ed1467bc70824f3a59897c929130e3))
- excessive logging
  ([#396](https://github.com/fredrikaverpil/neotest-golang/issues/396))
  ([e8c8c0d](https://github.com/fredrikaverpil/neotest-golang/commit/e8c8c0ddba1c7dbde4979815811c4e58243bcfd1))
- **init:** fixes to bootstrap and minimal_init
  ([#401](https://github.com/fredrikaverpil/neotest-golang/issues/401))
  ([364e0ac](https://github.com/fredrikaverpil/neotest-golang/commit/364e0acf76eac5d46cb15573b8cab928848f515a))

## [1.15.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.14.0...v1.15.0) (2025-09-21)

### Features

- introduce streaming test result processing
  ([#373](https://github.com/fredrikaverpil/neotest-golang/issues/373))
  ([cac1039](https://github.com/fredrikaverpil/neotest-golang/commit/cac1039b81e3ae8d8c616c2fa4b5bb2cf0bb6704))
- warn if go parser is missing
  ([#388](https://github.com/fredrikaverpil/neotest-golang/issues/388))
  ([2c86dab](https://github.com/fredrikaverpil/neotest-golang/commit/2c86dab20f4e7c7d18d870a5367dde82b3a66c23))

## [1.14.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.13.0...v1.14.0) (2025-06-10)

### Features

- add support for passing env vars to neotest runspec
  ([#361](https://github.com/fredrikaverpil/neotest-golang/issues/361))
  ([ad48689](https://github.com/fredrikaverpil/neotest-golang/commit/ad48689add21d7e4cefe09675411b50f53d8d8c2))

## [1.13.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.12.0...v1.13.0) (2025-05-31)

### Features

- treesitter main branch support (for checkhealth)
  ([#358](https://github.com/fredrikaverpil/neotest-golang/issues/358))
  ([4ada6a3](https://github.com/fredrikaverpil/neotest-golang/commit/4ada6a3d2e87920028fbbd5e87ebf9d46d055c82))
- treesitter main branch support (for testify)
  ([#355](https://github.com/fredrikaverpil/neotest-golang/issues/355))
  ([2b49a53](https://github.com/fredrikaverpil/neotest-golang/commit/2b49a5336cd0f35b181be0ebe457da39feecbaca))

## [1.12.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.11.1...v1.12.0) (2025-05-31)

### Features

- allow passing build tags when invoking neotest
  ([#348](https://github.com/fredrikaverpil/neotest-golang/issues/348))
  ([ec45664](https://github.com/fredrikaverpil/neotest-golang/commit/ec456641d6892ad2d917b9b690421d8ba8acd649))

## [1.11.1](https://github.com/fredrikaverpil/neotest-golang/compare/v1.11.0...v1.11.1) (2025-05-27)

### Bug Fixes

- typo ([#349](https://github.com/fredrikaverpil/neotest-golang/issues/349))
  ([8f69177](https://github.com/fredrikaverpil/neotest-golang/commit/8f6917774f66dfd90d534c77532f00305e5a7567))

## [1.11.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.10.3...v1.11.0) (2025-05-01)

### Features

- better build error detection (go 1.24)
  ([#298](https://github.com/fredrikaverpil/neotest-golang/issues/298))
  ([2804d04](https://github.com/fredrikaverpil/neotest-golang/commit/2804d04c4d6e9cfa4e4d3e5e1d730ef1ad0fb746))

## [1.10.3](https://github.com/fredrikaverpil/neotest-golang/compare/v1.10.2...v1.10.3) (2025-04-21)

### Bug Fixes

- **convert:** correct regex passed to go test -run for single test execution
  ([#340](https://github.com/fredrikaverpil/neotest-golang/issues/340))
  ([0bfda76](https://github.com/fredrikaverpil/neotest-golang/commit/0bfda76faab1c1e79d279506c99f6b703b19c509))

## [1.10.2](https://github.com/fredrikaverpil/neotest-golang/compare/v1.10.1...v1.10.2) (2025-02-18)

### Bug Fixes

- added outputMode = remote
  ([#299](https://github.com/fredrikaverpil/neotest-golang/issues/))
  ([261f695](https://github.com/fredrikaverpil/neotest-golang/commit/261f695cda63d203850f2bcdf5b21b0cfd76032e))

## [1.10.1](https://github.com/fredrikaverpil/neotest-golang/compare/v1.10.0...v1.10.1) (2025-02-12)

### Bug Fixes

- missing output from test execution
  ([#294](https://github.com/fredrikaverpil/neotest-golang/issues/294))
  ([17d7de3](https://github.com/fredrikaverpil/neotest-golang/commit/17d7de3ba15c913e73824b8d7410dbc517a06a70))

## [1.10.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.9.2...v1.10.0) (2025-02-10)

### Features

- optional regex for testify operand and import identifier
  ([#291](https://github.com/fredrikaverpil/neotest-golang/issues/291))
  ([8f0c4fd](https://github.com/fredrikaverpil/neotest-golang/commit/8f0c4fdadb63db5881f0e3e839a14b729ebb7ecc))

## [1.9.2](https://github.com/fredrikaverpil/neotest-golang/compare/v1.9.1...v1.9.2) (2025-02-07)

### Bug Fixes

- match directive in testify query
  ([#286](https://github.com/fredrikaverpil/neotest-golang/issues/286))
  ([247ffd9](https://github.com/fredrikaverpil/neotest-golang/commit/247ffd9de9f8b86bd426b7bd6686902ae500b506))
- testify operand not recognized
  ([#284](https://github.com/fredrikaverpil/neotest-golang/issues/284))
  ([78a0a1c](https://github.com/fredrikaverpil/neotest-golang/commit/78a0a1c49d95d562c8e7cd439fed29784e2e90c5))

## [1.9.1](https://github.com/fredrikaverpil/neotest-golang/compare/v1.9.0...v1.9.1) (2025-01-24)

### Bug Fixes

- `go test -f` needs backslash escaping on Windows
  ([#277](https://github.com/fredrikaverpil/neotest-golang/issues/277))
  ([3d259fd](https://github.com/fredrikaverpil/neotest-golang/commit/3d259fd31765f0a6a411f1f15a169392f539c19f))

## [1.9.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.8.0...v1.9.0) (2025-01-21)

### Features

- mkdocs ([#262](https://github.com/fredrikaverpil/neotest-golang/issues/262))
  ([3f6f3c8](https://github.com/fredrikaverpil/neotest-golang/commit/3f6f3c8d0ce696f9d91fad565c3013f5b3fb3b7c))

### Bug Fixes

- temporary fix for 'go list -json -f ...' on windows
  ([#278](https://github.com/fredrikaverpil/neotest-golang/issues/278))
  ([473f54b](https://github.com/fredrikaverpil/neotest-golang/commit/473f54b85bbaead6b29b793ff74eb7cc96bdd0b1))

## [1.8.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.7.3...v1.8.0) (2025-01-10)

### Features

- add option to sanitize test execution output
  ([#250](https://github.com/fredrikaverpil/neotest-golang/issues/250))
  ([dd9e5e1](https://github.com/fredrikaverpil/neotest-golang/commit/dd9e5e1699b0c42bbaaf2df9f3dea71ce3e090f0))

## [1.7.3](https://github.com/fredrikaverpil/neotest-golang/compare/v1.7.2...v1.7.3) (2025-01-04)

### Performance Improvements

- run 'go test' from cwd closer to tests
  ([#252](https://github.com/fredrikaverpil/neotest-golang/issues/252))
  ([f88f514](https://github.com/fredrikaverpil/neotest-golang/commit/f88f514c26b12356259a65a17cfb9d4ede90b425))

## [1.7.2](https://github.com/fredrikaverpil/neotest-golang/compare/v1.7.1...v1.7.2) (2025-01-02)

### Performance Improvements

- lower 'go list' JSON payload size
  ([#248](https://github.com/fredrikaverpil/neotest-golang/issues/248))
  ([4244d8f](https://github.com/fredrikaverpil/neotest-golang/commit/4244d8f81491ec4677d7bb90254c129450d61ea4))
- more efficient 'go list' $cwd
  ([#246](https://github.com/fredrikaverpil/neotest-golang/issues/246))
  ([770dd49](https://github.com/fredrikaverpil/neotest-golang/commit/770dd49a5edd71d517b726f32d12d99dc9ac97ee))
- vim.fn.json_decode -&gt; vim.json.decode
  ([#249](https://github.com/fredrikaverpil/neotest-golang/issues/249))
  ([e4b0770](https://github.com/fredrikaverpil/neotest-golang/commit/e4b07704bb0cfd64ac60ca828ac0683b7da1d259))

## [1.7.1](https://github.com/fredrikaverpil/neotest-golang/compare/v1.7.0...v1.7.1) (2024-12-29)

### Bug Fixes

- asssume .go file in root
  ([#241](https://github.com/fredrikaverpil/neotest-golang/issues/241))
  ([3799619](https://github.com/fredrikaverpil/neotest-golang/commit/37996199ffac7dc23b88732fe7e3bc99417cf156))
- only detect t.Run
  ([#244](https://github.com/fredrikaverpil/neotest-golang/issues/244))
  ([bd8e69e](https://github.com/fredrikaverpil/neotest-golang/commit/bd8e69ea606237c5e441f72ccf67fa774858b5dd))
- vim.loop -&gt; vim.uv
  ([#243](https://github.com/fredrikaverpil/neotest-golang/issues/243))
  ([09b29c4](https://github.com/fredrikaverpil/neotest-golang/commit/09b29c40d7c87a39cde73606d54cc1ed4ffc7e08))

## [1.7.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.6.3...v1.7.0) (2024-12-27)

### Features

- write logs to adapter-specific file
  ([#239](https://github.com/fredrikaverpil/neotest-golang/issues/239))
  ([5eabe6f](https://github.com/fredrikaverpil/neotest-golang/commit/5eabe6fcde5d4325e5bb5915cad06d2ae8ae5321))

## [1.6.3](https://github.com/fredrikaverpil/neotest-golang/compare/v1.6.2...v1.6.3) (2024-12-19)

### Bug Fixes

- false positive on structs
  ([#235](https://github.com/fredrikaverpil/neotest-golang/issues/235))
  ([1de0bef](https://github.com/fredrikaverpil/neotest-golang/commit/1de0befa2d09a824a9cba7f9b0a6c4d84d1dbe88))

## [1.6.2](https://github.com/fredrikaverpil/neotest-golang/compare/v1.6.1...v1.6.2) (2024-12-13)

### Bug Fixes

- recursively run tests for dir
  ([#230](https://github.com/fredrikaverpil/neotest-golang/issues/230))
  ([3927ac9](https://github.com/fredrikaverpil/neotest-golang/commit/3927ac97ee0a1df5a2397ea9d6b04a2aa4c9c61e))

## [1.6.1](https://github.com/fredrikaverpil/neotest-golang/compare/v1.6.0...v1.6.1) (2024-12-08)

### Bug Fixes

- properly handle XTestGoFiles
  ([#225](https://github.com/fredrikaverpil/neotest-golang/issues/225))
  ([04f3d44](https://github.com/fredrikaverpil/neotest-golang/commit/04f3d444c05ec06db6939c56e134488a807a88bc))

## [1.6.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.5.0...v1.6.0) (2024-12-07)

### Features

- show build error in test output
  ([#219](https://github.com/fredrikaverpil/neotest-golang/issues/219))
  ([51a165e](https://github.com/fredrikaverpil/neotest-golang/commit/51a165e0b9d6c757d9da2b467b3c05e61f54a8ee))
- support table tests without named keys
  ([#156](https://github.com/fredrikaverpil/neotest-golang/issues/156))
  ([e87c2d3](https://github.com/fredrikaverpil/neotest-golang/commit/e87c2d3b4530ec6a556c14f995ec7f2f312814d1))
- option to use DAP without nvim-dap-go
  ([#216](https://github.com/fredrikaverpil/neotest-golang/issues/216))
  ([219ac82](https://github.com/fredrikaverpil/neotest-golang/commit/219ac8289db58802aaa331d499e8610bfcd861c0))

### Bug Fixes

- add output colorization to position executed by user
  ([#220](https://github.com/fredrikaverpil/neotest-golang/issues/220))
  ([cdb0eb0](https://github.com/fredrikaverpil/neotest-golang/commit/cdb0eb0edfedcdf145972fdbe19fb95d17d987c2))

## [1.5.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.4.0...v1.5.0) (2024-11-03)

### Features

- **checkhealth:** add check for CGO_ENABLED and -race arg
  ([#212](https://github.com/fredrikaverpil/neotest-golang/issues/212))
  ([654d8c4](https://github.com/fredrikaverpil/neotest-golang/commit/654d8c4e92cf305c1c61eefa782b4307a5005475))
- **checkhealth:** windows warnings to minimize troubleshooting
  ([#213](https://github.com/fredrikaverpil/neotest-golang/issues/213))
  ([bba9bc1](https://github.com/fredrikaverpil/neotest-golang/commit/bba9bc147a66c47537da280befdd0eda9c320966))

## [1.4.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.3.0...v1.4.0) (2024-10-28)

### Features

- test output color
  ([#208](https://github.com/fredrikaverpil/neotest-golang/issues/208))
  ([47ba93e](https://github.com/fredrikaverpil/neotest-golang/commit/47ba93efd98f9e80d80d3fb5e8ca72217c74b7f7))

## [1.3.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.2.0...v1.3.0) (2024-10-14)

### Features

- **dap:** add support for debugging tests in a file
  ([#205](https://github.com/fredrikaverpil/neotest-golang/issues/205))
  ([a82e9b8](https://github.com/fredrikaverpil/neotest-golang/commit/a82e9b87753aba970d6a2168e79896379f4607b7))
- **dap:** pass dap-go opts as function
  ([#195](https://github.com/fredrikaverpil/neotest-golang/issues/195))
  ([24ed4cf](https://github.com/fredrikaverpil/neotest-golang/commit/24ed4cf294b8793280ac3a978673622156df7bd7))
- gotestsum
  ([#150](https://github.com/fredrikaverpil/neotest-golang/issues/150))
  ([1837348](https://github.com/fredrikaverpil/neotest-golang/commit/1837348e444743949de33249aefddf3a420bdeba))

### Bug Fixes

- **dap:** use test filepath from neotest positions
  ([#202](https://github.com/fredrikaverpil/neotest-golang/issues/202))
  ([8779ea0](https://github.com/fredrikaverpil/neotest-golang/commit/8779ea0b595d4149895b065960f85481e575f8a3))

## [1.2.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.1.1...v1.2.0) (2024-09-18)

### Features

- add ability to pass args as function instead of table
  ([#188](https://github.com/fredrikaverpil/neotest-golang/issues/188))
  ([c5df84c](https://github.com/fredrikaverpil/neotest-golang/commit/c5df84cddf75166cf5b81b9385c6bd2858d50aed))

## [1.1.1](https://github.com/fredrikaverpil/neotest-golang/compare/v1.1.0...v1.1.1) (2024-09-09)

### Bug Fixes

- do not detect TestMain as test function
  ([#183](https://github.com/fredrikaverpil/neotest-golang/issues/183))
  ([b96b1cb](https://github.com/fredrikaverpil/neotest-golang/commit/b96b1cb3caf19830a56717e2f4e42359af5caaac))

## [1.1.0](https://github.com/fredrikaverpil/neotest-golang/compare/v1.0.0...v1.1.0) (2024-09-09)

### Features

- show compilation failure as test output
  ([#176](https://github.com/fredrikaverpil/neotest-golang/issues/176))
  ([4c95fac](https://github.com/fredrikaverpil/neotest-golang/commit/4c95fac7268f365e6aa1f7e9b438b5ea161437c9))
- added go_list_args option to configuration
  ([#172](https://github.com/fredrikaverpil/neotest-golang/issues/172))
  ([a4d9968](https://github.com/fredrikaverpil/neotest-golang/commit/a4d99687c50259c25fa0e17d268ddbe2dad88abe))

### Bug Fixes

- keep all lines until next log entry
  ([#179](https://github.com/fredrikaverpil/neotest-golang/issues/179))
  ([8e3698a](https://github.com/fredrikaverpil/neotest-golang/commit/8e3698a7882dd9030c0033c5fe6a54df3d96ecde))
- use build flags for delve in dap-go config
  ([#178](https://github.com/fredrikaverpil/neotest-golang/issues/178))
  ([71f7151](https://github.com/fredrikaverpil/neotest-golang/commit/71f7151dae1a557f2a1732ff93dbf39c3df123c1))

## [1.0.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.11.0...v1.0.0) (2024-08-17)

### ⚠ BREAKING CHANGES

- broken 'go list' report on some systems (requires nvim 0.10.0)
  ([#167](https://github.com/fredrikaverpil/neotest-golang/issues/167))

### Bug Fixes

- broken 'go list' report on some systems
  ([#167](https://github.com/fredrikaverpil/neotest-golang/issues/167))
  ([26d937f](https://github.com/fredrikaverpil/neotest-golang/commit/26d937f53d9566a401797e3a50a946f42c4b500c))

## [0.11.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.10.0...v0.11.0) (2024-08-01)

### Features

- support luarocks/rocks.nvim
  ([#154](https://github.com/fredrikaverpil/neotest-golang/issues/154))
  ([d040988](https://github.com/fredrikaverpil/neotest-golang/commit/d040988cceb319e93f666220c6b2c46bc4ed1f60))

## [0.10.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.9.1...v0.10.0) (2024-07-23)

### Features

- windows support
  ([#149](https://github.com/fredrikaverpil/neotest-golang/issues/149))
  ([956ba1b](https://github.com/fredrikaverpil/neotest-golang/commit/956ba1b60a1afabf0ef9b4a096b81f6d0ba51703))

## [0.9.1](https://github.com/fredrikaverpil/neotest-golang/compare/v0.9.0...v0.9.1) (2024-07-15)

### Bug Fixes

- **dap:** show config error, remove excessive regex characters from test name
  ([#141](https://github.com/fredrikaverpil/neotest-golang/issues/141))
  ([91dabb0](https://github.com/fredrikaverpil/neotest-golang/commit/91dabb01aef5ba3e0e7db86ff9d6dc66c58c65af))

## [0.9.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.8.1...v0.9.0) (2024-07-15)

### Features

- add logger
  ([#138](https://github.com/fredrikaverpil/neotest-golang/issues/138))
  ([d7cf086](https://github.com/fredrikaverpil/neotest-golang/commit/d7cf0861e1b9b1c08ef8fdfa0ffbb68788294656))

## [0.8.1](https://github.com/fredrikaverpil/neotest-golang/compare/v0.8.0...v0.8.1) (2024-07-14)

### Bug Fixes

- include sub-test in test output
  ([#133](https://github.com/fredrikaverpil/neotest-golang/issues/133))
  ([50c3d56](https://github.com/fredrikaverpil/neotest-golang/commit/50c3d569a57157e73216582a638cbb9fde023424))

## [0.8.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.7.0...v0.8.0) (2024-07-13)

### Features

- re-generate testify lookup
  ([#128](https://github.com/fredrikaverpil/neotest-golang/issues/128))
  ([b26c220](https://github.com/fredrikaverpil/neotest-golang/commit/b26c220021f6dd42553f075f528dc0b1812522bd))

### Bug Fixes

- always recreate lookup for file
  ([#131](https://github.com/fredrikaverpil/neotest-golang/issues/131))
  ([01792c4](https://github.com/fredrikaverpil/neotest-golang/commit/01792c4e56d17a9bfce39ac10acd4d9f242b50a1))
- find_upwards could go into infinite loop
  ([#129](https://github.com/fredrikaverpil/neotest-golang/issues/129))
  ([b9cc68c](https://github.com/fredrikaverpil/neotest-golang/commit/b9cc68c9bcb8465122460addb25b2b1df0bbb0cb))

## [0.7.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.6.1...v0.7.0) (2024-07-13)

### Features

- add healthcheck
  ([#123](https://github.com/fredrikaverpil/neotest-golang/issues/123))
  ([2e34efd](https://github.com/fredrikaverpil/neotest-golang/commit/2e34efdee206bc9830cd387e3f26e4531fb1e19a))

### Bug Fixes

- discussion form
  ([#125](https://github.com/fredrikaverpil/neotest-golang/issues/125))
  ([ef0d561](https://github.com/fredrikaverpil/neotest-golang/commit/ef0d561686d57069f712d460a11dfc3d8012626a))
- improve discussions form further
  ([#127](https://github.com/fredrikaverpil/neotest-golang/issues/127))
  ([b63ff72](https://github.com/fredrikaverpil/neotest-golang/commit/b63ff721c9d8bca09aded7377e8e72167c8910d1))
- invalid discussion form (again)
  ([#126](https://github.com/fredrikaverpil/neotest-golang/issues/126))
  ([a0cc974](https://github.com/fredrikaverpil/neotest-golang/commit/a0cc9746441f6a243b22e60689d477b19bff06cd))

## [0.6.1](https://github.com/fredrikaverpil/neotest-golang/compare/v0.6.0...v0.6.1) (2024-07-11)

### Bug Fixes

- remove dependency on 'find' executable
  ([#112](https://github.com/fredrikaverpil/neotest-golang/issues/112))
  ([885baab](https://github.com/fredrikaverpil/neotest-golang/commit/885baab15ad240e318d25c24e3544cfb26e44110))
- runspec for dir/file did not properly detect go package
  ([#110](https://github.com/fredrikaverpil/neotest-golang/issues/110))
  ([c9c5e33](https://github.com/fredrikaverpil/neotest-golang/commit/c9c5e33186b8c4c1e94cdbad4d496b2411af8381))

## [0.6.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.5.2...v0.6.0) (2024-07-11)

### Features

- testify test suite support
  ([#58](https://github.com/fredrikaverpil/neotest-golang/issues/58))
  ([d723241](https://github.com/fredrikaverpil/neotest-golang/commit/d723241f49c3413ec9fc6a5be20aa3410b345834))

## [0.5.2](https://github.com/fredrikaverpil/neotest-golang/compare/v0.5.1...v0.5.2) (2024-07-08)

### Bug Fixes

- search for go.mod up until home folder
  ([#104](https://github.com/fredrikaverpil/neotest-golang/issues/104))
  ([7ec910c](https://github.com/fredrikaverpil/neotest-golang/commit/7ec910c0f2a1a1a2294d700ad81e70fcd2e97739))

## [0.5.1](https://github.com/fredrikaverpil/neotest-golang/compare/v0.5.0...v0.5.1) (2024-07-05)

### Bug Fixes

- escape regex characters in test name
  ([#96](https://github.com/fredrikaverpil/neotest-golang/issues/96))
  ([a9042b6](https://github.com/fredrikaverpil/neotest-golang/commit/a9042b6a601c4123c9f84de5df113cd46735dac3))

## [0.5.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.4.0...v0.5.0) (2024-07-05)

### Features

- run all tests in file with one 'go test' command
  ([#92](https://github.com/fredrikaverpil/neotest-golang/issues/92))
  ([535d695](https://github.com/fredrikaverpil/neotest-golang/commit/535d695657d445624b0d139291af649972fc7c21))

## [0.4.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.3.1...v0.4.0) (2024-07-03)

### Features

- experimental gotestsum support and larger refactoring
  ([#81](https://github.com/fredrikaverpil/neotest-golang/issues/81))
  ([8672472](https://github.com/fredrikaverpil/neotest-golang/commit/8672472905cee881a376344ca065ee9628639403))

### Bug Fixes

- dap error ([#88](https://github.com/fredrikaverpil/neotest-golang/issues/88))
  ([d9b0bb2](https://github.com/fredrikaverpil/neotest-golang/commit/d9b0bb2e974294d3f016ba1b4ed62bdd618974ce))

## [0.3.1](https://github.com/fredrikaverpil/neotest-golang/compare/v0.3.0...v0.3.1) (2024-07-03)

### Bug Fixes

- remove test suite AST-detection (still in POC)
  ([#85](https://github.com/fredrikaverpil/neotest-golang/issues/85))
  ([3766f89](https://github.com/fredrikaverpil/neotest-golang/commit/3766f899de542195ac1d8d0299f6979a15457d20))

## [0.3.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.2.0...v0.3.0) (2024-07-03)

### Features

- core test output parsing
  ([#82](https://github.com/fredrikaverpil/neotest-golang/issues/82))
  ([e4d8020](https://github.com/fredrikaverpil/neotest-golang/commit/e4d8020a9df2883f0cf417d37aaf79a0759a4473)),
  closes [#4](https://github.com/fredrikaverpil/neotest-golang/issues/4)

## [0.2.0](https://github.com/fredrikaverpil/neotest-golang/compare/v0.1.2...v0.2.0) (2024-06-29)

### Features

- support table tests defined in for loop
  ([#71](https://github.com/fredrikaverpil/neotest-golang/issues/71))
  ([5d13357](https://github.com/fredrikaverpil/neotest-golang/commit/5d1335746d8975f736ce3ca9a9eec72a1412c39d))

### Bug Fixes

- do not allow test skipping
  ([#72](https://github.com/fredrikaverpil/neotest-golang/issues/72))
  ([8973d54](https://github.com/fredrikaverpil/neotest-golang/commit/8973d5449fbcfa32fd2b786cded748450b188844))
- regexp character escaping
  ([#70](https://github.com/fredrikaverpil/neotest-golang/issues/70))
  ([37f8877](https://github.com/fredrikaverpil/neotest-golang/commit/37f887739ace41810dcd1a10cb2d650c5524831f))

## [0.1.2](https://github.com/fredrikaverpil/neotest-golang/compare/v0.1.1...v0.1.2) (2024-06-28)

### Bug Fixes

- escaping of []{} brackets were missing
  ([#64](https://github.com/fredrikaverpil/neotest-golang/issues/64))
  ([2dcc9e9](https://github.com/fredrikaverpil/neotest-golang/commit/2dcc9e90d2d72b9d9ff41260b4dba1a319c369e6))
- options not returned
  ([#63](https://github.com/fredrikaverpil/neotest-golang/issues/63))
  ([18c31a9](https://github.com/fredrikaverpil/neotest-golang/commit/18c31a9373198a45397e2d6afa091390707c5e5c))

## [0.1.1](https://github.com/fredrikaverpil/neotest-golang/compare/v0.1.0...v0.1.1) (2024-06-25)

### Bug Fixes

- remove timeout from default args
  ([#56](https://github.com/fredrikaverpil/neotest-golang/issues/56))
  ([b3821da](https://github.com/fredrikaverpil/neotest-golang/commit/b3821daa8ca276bba9688740d5393f9f4d517642))

## 0.1.0 (2024-06-24)

Initial release.
