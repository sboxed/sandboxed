# Change Log

All notable changes to this project will be documented in this file.
See [Conventional Commits](https://conventionalcommits.org) for commit guidelines.

## [0.3.1](https://github.com/sboxed/sandboxed/compare/v0.3.0...v0.3.1) (2026-12-16)


### Bug Fixes

* **cli:** support async main during headless rendering ([#11](https://github.com/sboxed/sandboxed/issues/11)) ([4536f68](https://github.com/sboxed/sandboxed/commit/4536f68add98f96df299c550e740138a5273f864)), closes [#9](https://github.com/sboxed/sandboxed/issues/9)
* **sandboxed:** clarify ProviderScope mount assertion message ([#10](https://github.com/sboxed/sandboxed/issues/10)) ([eb0d91a](https://github.com/sboxed/sandboxed/commit/eb0d91a82e5892390f775391e108734e9a1dbd8d))

## [0.3.0](https://github.com/sboxed/sandboxed/compare/v0.2.1...v0.3.0) (2026-12-09)


### Features

* add live and headless Sandboxed CLI workflows ([fe556ad](https://github.com/sboxed/sandboxed/commit/fe556ad0306764d6d4ef5c29ce841a5b7f2cf48b))
* **sandboxed_cli:** add lossless video recording formats ([a0037ad](https://github.com/sboxed/sandboxed/commit/a0037ad245d5932394f8ce08713aa2fdb0368c39))
* **sandboxed_cli:** record stories as MP4 ([70261a9](https://github.com/sboxed/sandboxed/commit/70261a99dcd3141f159dbbc0f5aaf99e6b20f94d))
* **sandboxed_cli:** support composited story captures ([4a677af](https://github.com/sboxed/sandboxed/commit/4a677af58cfaabe34b851458de8c115225daa7df))
* **sandboxed_cli:** support state overrides when rendering stories ([2e3ddee](https://github.com/sboxed/sandboxed/commit/2e3ddeeb793e4c2b18586c72b5e18998ea69f2d1))


### Bug Fixes

* preserve viewer state in deep links ([5b1d4fb](https://github.com/sboxed/sandboxed/commit/5b1d4fbae3aed95d845a5fb6e8115806739041ba))
* **sandboxed_cli:** preserve shadows in headless captures ([5353ff0](https://github.com/sboxed/sandboxed/commit/5353ff055a2317b45e785b291f255e0997423932))

## [0.2.1](https://github.com/sboxed/sandboxed/compare/v0.2.0...v0.2.1) (2026-11-06)


### Bug Fixes

* **release:** preserve package changelog history ([219976b](https://github.com/sboxed/sandboxed/commit/219976b0b16f36307bf661b7656a4dfe8f5b13a5))

## [0.2.0](https://github.com/sboxed/sandboxed/compare/v0.1.9...v0.2.0) (2026-11-06)


### ⚠ BREAKING CHANGES

* **deps:** require Dart 3.13 and Flutter 3.47. Material APIs use package:material_ui/material_ui.dart.

### Bug Fixes

* clear Dart analyzer diagnostics ([9ad03c3](https://github.com/sboxed/sandboxed/commit/9ad03c343672e94807281e844741046ebd362d41))
* **generator:** enable Material assets ([c6f249c](https://github.com/sboxed/sandboxed/commit/c6f249c6da0934d04753b7d1770babfe3a78d9f1))


### Miscellaneous Chores

* **deps:** upgrade Flutter dependencies ([76528ff](https://github.com/sboxed/sandboxed/commit/76528ff512feffc87ba3e427c140737870dad77f))

## 2026-08-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.9+2`](#sandboxed---v0192)

---

#### `sandboxed` - `v0.1.9+2`

 - **REFACTOR**(riverpod): remove provider codegen.


## 2026-03-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.9+1`](#sandboxed---v0191)
 - [`sandboxed_cli` - `v0.0.2+3`](#sandboxed_cli---v0023)
 - [`sandboxed_core` - `v0.1.6+1`](#sandboxed_core---v0161)
 - [`sandboxed_generator` - `v0.1.7+2`](#sandboxed_generator---v0172)
 - [`sandboxed_test` - `v0.0.3+2`](#sandboxed_test---v0032)
 - [`sandboxed_ui_kit` - `v0.1.3+5`](#sandboxed_ui_kit---v0135)

---

#### `sandboxed` - `v0.1.9+1`

 - **FIX**: replace sboxed.dev links with sboxed.com in pubspec files.

#### `sandboxed_cli` - `v0.0.2+3`

 - **FIX**: replace sboxed.dev links with sboxed.com in pubspec files.

#### `sandboxed_core` - `v0.1.6+1`

 - **FIX**: replace sboxed.dev links with sboxed.com in pubspec files.

#### `sandboxed_generator` - `v0.1.7+2`

 - **FIX**: replace sboxed.dev links with sboxed.com in pubspec files.

#### `sandboxed_test` - `v0.0.3+2`

 - **FIX**: replace sboxed.dev links with sboxed.com in pubspec files.

#### `sandboxed_ui_kit` - `v0.1.3+5`

 - **FIX**: replace sboxed.dev links with sboxed.com in pubspec files.


## 2026-02-18

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed_generator` - `v0.1.7+1`](#sandboxed_generator---v0171)

---

#### `sandboxed_generator` - `v0.1.7+1`

 - **REFACTOR**: bump analyzer version.


## 2026-02-12

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.9`](#sandboxed---v019)
 - [`sandboxed_core` - `v0.1.6`](#sandboxed_core---v016)
 - [`sandboxed_generator` - `v0.1.7`](#sandboxed_generator---v017)
 - [`sandboxed_ui_kit` - `v0.1.3+4`](#sandboxed_ui_kit---v0134)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `sandboxed_ui_kit` - `v0.1.3+4`

---

#### `sandboxed` - `v0.1.9`

 - **REFACTOR**: replace auto_route with custom routing implementation.
 - **FEAT**: implement TextStyle showcase and editor components.

#### `sandboxed_core` - `v0.1.6`

 - **FEAT**: introduce generic parameters handling and error widget.
 - **FEAT**: implement TextStyle showcase and editor components.

#### `sandboxed_generator` - `v0.1.7`

 - **FEAT**: introduce generic parameters handling and error widget.
 - **FEAT**: implement TextStyle showcase and editor components.


## 2026-02-09

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.8`](#sandboxed---v018)
 - [`sandboxed_generator` - `v0.1.6`](#sandboxed_generator---v016)
 - [`sandboxed_ui_kit` - `v0.1.3+3`](#sandboxed_ui_kit---v0133)

---

#### `sandboxed` - `v0.1.8`

 - **REFACTOR**: update element imports and adjust OverlayPortal usage in UI components.
 - **FIX**: fix sandboxed theme is not built if custom theme provided.
 - **FIX**: change default params addon order.
 - **FIX**(addons): fix viewport addon editor not updating.
 - **FEAT**: add Justfile and generate commands for sandboxed packages and apps.

#### `sandboxed_generator` - `v0.1.6`

 - **REFACTOR**: update element imports and adjust OverlayPortal usage in UI components.
 - **FEAT**: add Justfile and generate commands for sandboxed packages and apps.

#### `sandboxed_ui_kit` - `v0.1.3+3`

 - **REFACTOR**: update element imports and adjust OverlayPortal usage in UI components.


## 2025-10-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.7+2`](#sandboxed---v0172)

---

#### `sandboxed` - `v0.1.7+2`

 - **FIX**(explorer): fix components and modules are shuffled.


## 2025-10-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.7+1`](#sandboxed---v0171)

---

#### `sandboxed` - `v0.1.7+1`

 - **FIX**(panels): fix panels not visible in initial settings state.


## 2025-10-16

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.7`](#sandboxed---v017)
 - [`sandboxed_core` - `v0.1.5`](#sandboxed_core---v015)
 - [`sandboxed_generator` - `v0.1.5+4`](#sandboxed_generator---v0154)
 - [`sandboxed_ui_kit` - `v0.1.3+2`](#sandboxed_ui_kit---v0132)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `sandboxed_generator` - `v0.1.5+4`
 - `sandboxed_ui_kit` - `v0.1.3+2`

---

#### `sandboxed` - `v0.1.7`

 - **FEAT**(layout): introduce panel addons, add right and bottom panel support.
 - **FEAT**(addons): add time dilation addon.
 - **FEAT**: add component and story order field for sorting nodes in tree.

#### `sandboxed_core` - `v0.1.5`

 - **FEAT**: add component and story order field for sorting nodes in tree.


## 2025-10-15

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.6`](#sandboxed---v016)
 - [`sandboxed_core` - `v0.1.4`](#sandboxed_core---v014)
 - [`sandboxed_generator` - `v0.1.5+3`](#sandboxed_generator---v0153)
 - [`sandboxed_ui_kit` - `v0.1.3+1`](#sandboxed_ui_kit---v0131)

---

#### `sandboxed` - `v0.1.6`

 - **REFACTOR**: fix all warnings.
 - **FEAT**: restore iterable type from hint value if provided.

#### `sandboxed_core` - `v0.1.4`

 - **FEAT**: restore iterable type from hint value if provided.

#### `sandboxed_generator` - `v0.1.5+3`

 - **REFACTOR**: fix all warnings.

#### `sandboxed_ui_kit` - `v0.1.3+1`

 - **REFACTOR**: fix all warnings.


## 2025-10-15

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.5`](#sandboxed---v015)
 - [`sandboxed_generator` - `v0.1.5+2`](#sandboxed_generator---v0152)
 - [`sandboxed_ui_kit` - `v0.1.3`](#sandboxed_ui_kit---v013)

---

#### `sandboxed` - `v0.1.5`

 - **FIX**: fix splitted theme addon error in apps without theme.
 - **FEAT**(settings): add feature flags to settings page.
 - **FEAT**(explorer): support dense tree mode.

#### `sandboxed_generator` - `v0.1.5+2`

 - **FIX**(generator): fix generated code formatted incorrectly.

#### `sandboxed_ui_kit` - `v0.1.3`

 - **FEAT**(explorer): support dense tree mode.


## 2025-10-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.4+1`](#sandboxed---v0141)
 - [`sandboxed_cli` - `v0.0.2+2`](#sandboxed_cli---v0022)
 - [`sandboxed_core` - `v0.1.3+1`](#sandboxed_core---v0131)
 - [`sandboxed_generator` - `v0.1.5+1`](#sandboxed_generator---v0151)
 - [`sandboxed_test` - `v0.0.3+1`](#sandboxed_test---v0031)
 - [`sandboxed_ui_kit` - `v0.1.2+1`](#sandboxed_ui_kit---v0121)

---

#### `sandboxed` - `v0.1.4+1`

 - **DOCS**: ignore LICENSE.md in pub.
 - **DOCS**: symlink license files.
 - **DOCS**: rename license files.

#### `sandboxed_cli` - `v0.0.2+2`

 - **DOCS**: symlink license files.
 - **DOCS**: rename license files.

#### `sandboxed_core` - `v0.1.3+1`

 - **DOCS**: ignore LICENSE.md in pub.
 - **DOCS**: symlink license files.
 - **DOCS**: rename license files.

#### `sandboxed_generator` - `v0.1.5+1`

 - **DOCS**: ignore LICENSE.md in pub.
 - **DOCS**: symlink license files.
 - **DOCS**: rename license files.

#### `sandboxed_test` - `v0.0.3+1`

 - **DOCS**: ignore LICENSE.md in pub.
 - **DOCS**: symlink license files.
 - **DOCS**: rename license files.

#### `sandboxed_ui_kit` - `v0.1.2+1`

 - **DOCS**: ignore LICENSE.md in pub.
 - **DOCS**: symlink license files.
 - **DOCS**: rename license files.


## 2025-10-13

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandbox_feature` - `v1.1.0`](#sandbox_feature---v110)
 - [`sandboxed` - `v0.1.4`](#sandboxed---v014)
 - [`sandboxed_cli` - `v0.0.2+1`](#sandboxed_cli---v0021)
 - [`sandboxed_core` - `v0.1.3`](#sandboxed_core---v013)
 - [`sandboxed_generator` - `v0.1.5`](#sandboxed_generator---v015)
 - [`sandboxed_test` - `v0.0.3`](#sandboxed_test---v003)
 - [`sandboxed_ui_kit` - `v0.1.2`](#sandboxed_ui_kit---v012)

---

#### `sandbox_feature` - `v1.1.0`

 - **FEAT**: rewrite param system to be extensible.

#### `sandboxed` - `v0.1.4`

 - **FEAT**(params): add edge insets param editor.
 - **FEAT**: add interface scale setting.
 - **FEAT**: rewrite param system to be extensible.
 - **DOCS**: update license terms.

#### `sandboxed_cli` - `v0.0.2+1`

 - **DOCS**: update license terms.

#### `sandboxed_core` - `v0.1.3`

 - **FEAT**(params): add edge insets param editor.
 - **FEAT**: rewrite param system to be extensible.
 - **DOCS**: update license terms.

#### `sandboxed_generator` - `v0.1.5`

 - **FEAT**(params): add edge insets param editor.
 - **FEAT**: rewrite param system to be extensible.
 - **DOCS**: update license terms.

#### `sandboxed_test` - `v0.0.3`

 - **FEAT**: rewrite param system to be extensible.
 - **DOCS**: update license terms.

#### `sandboxed_ui_kit` - `v0.1.2`

 - **FEAT**(ui_kit): add tooltip widget.
 - **FEAT**: rewrite param system to be extensible.
 - **DOCS**: update license terms.


## 2025-08-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.3`](#sandboxed---v013)
 - [`sandboxed_cli` - `v0.0.2`](#sandboxed_cli---v002)
 - [`sandboxed_core` - `v0.1.2`](#sandboxed_core---v012)
 - [`sandboxed_generator` - `v0.1.4`](#sandboxed_generator---v014)
 - [`sandboxed_test` - `v0.0.2`](#sandboxed_test---v002)
 - [`sandboxed_ui_kit` - `v0.1.1`](#sandboxed_ui_kit---v011)

---

#### `sandboxed` - `v0.1.3`

 - **FEAT**(generator): update code generator to new analyzer.

#### `sandboxed_cli` - `v0.0.2`

 - **FEAT**(generator): update code generator to new analyzer.

#### `sandboxed_core` - `v0.1.2`

 - **FEAT**(generator): update code generator to new analyzer.

#### `sandboxed_generator` - `v0.1.4`

 - **FEAT**(generator): update code generator to new analyzer.

#### `sandboxed_test` - `v0.0.2`

 - **FEAT**(generator): update code generator to new analyzer.

#### `sandboxed_ui_kit` - `v0.1.1`

 - **FEAT**(generator): update code generator to new analyzer.


## 2025-08-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.2+6`](#sandboxed---v0126)

---

#### `sandboxed` - `v0.1.2+6`

 - **FIX**(deps): remove custom_lint dependency.


## 2025-07-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed_core` - `v0.1.1+2`](#sandboxed_core---v0112)
 - [`sandboxed_generator` - `v0.1.3+3`](#sandboxed_generator---v0133)
 - [`sandboxed_ui_kit` - `v0.1.0+5`](#sandboxed_ui_kit---v0105)
 - [`sandboxed` - `v0.1.2+5`](#sandboxed---v0125)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `sandboxed` - `v0.1.2+5`

---

#### `sandboxed_core` - `v0.1.1+2`

 - **FIX**: fix meta for abstract class generated errors.

#### `sandboxed_generator` - `v0.1.3+3`

 - **FIX**: fix meta for abstract class generated errors.

#### `sandboxed_ui_kit` - `v0.1.0+5`

 - **FIX**: fix meta for abstract class generated errors.


## 2025-07-21

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.2+4`](#sandboxed---v0124)
 - [`sandboxed_generator` - `v0.1.3+2`](#sandboxed_generator---v0132)

---

#### `sandboxed` - `v0.1.2+4`

 - **REFACTOR**: regenerate code.
 - **FIX**: migrate from deprecations.
 - **DOCS**: update README.

#### `sandboxed_generator` - `v0.1.3+2`

 - **FIX**: migrate from deprecations.
 - **FIX**(pubspec): update version constraints to make package widely usable.


## 2025-05-07

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.2+3`](#sandboxed---v0123)

---

#### `sandboxed` - `v0.1.2+3`

 - **FIX**(sandboxed): fix table error on web.


## 2025-05-07

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.2+2`](#sandboxed---v0122)

---

#### `sandboxed` - `v0.1.2+2`

 - **REFACTOR**: remove wip widget.
 - **DOCS**: update logo resolution.


## 2025-05-02

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.2+1`](#sandboxed---v0121)
 - [`sandboxed_core` - `v0.1.1+1`](#sandboxed_core---v0111)
 - [`sandboxed_generator` - `v0.1.3+1`](#sandboxed_generator---v0131)
 - [`sandboxed_test` - `v0.0.1+1`](#sandboxed_test---v0011)
 - [`sandboxed_ui_kit` - `v0.1.0+4`](#sandboxed_ui_kit---v0104)

---

#### `sandboxed` - `v0.1.2+1`

 - **DOCS**: fix links in readme.

#### `sandboxed_core` - `v0.1.1+1`

 - **DOCS**: fix links in readme.

#### `sandboxed_generator` - `v0.1.3+1`

 - **DOCS**: fix links in readme.

#### `sandboxed_test` - `v0.0.1+1`

 - **DOCS**: fix links in readme.

#### `sandboxed_ui_kit` - `v0.1.0+4`

 - **DOCS**: fix links in readme.


## 2025-05-02

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.2`](#sandboxed---v012)
 - [`sandboxed_core` - `v0.1.1`](#sandboxed_core---v011)
 - [`sandboxed_generator` - `v0.1.3`](#sandboxed_generator---v013)
 - [`sandboxed_ui_kit` - `v0.1.0+3`](#sandboxed_ui_kit---v0103)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `sandboxed_ui_kit` - `v0.1.0+3`

---

#### `sandboxed` - `v0.1.2`

 - **FEAT**(sandboxed_core): enhance dynamic parameter handling and default value resolution.

#### `sandboxed_core` - `v0.1.1`

 - **FIX**(core): correct tag resolver functionality in TagsResolver class.
 - **FEAT**(sandboxed_core): enhance dynamic parameter handling and default value resolution.

#### `sandboxed_generator` - `v0.1.3`

 - **FEAT**(sandboxed_core): enhance dynamic parameter handling and default value resolution.


## 2025-05-01

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed_core` - `v0.1.0+2`](#sandboxed_core---v0102)
 - [`sandboxed_generator` - `v0.1.2`](#sandboxed_generator---v012)
 - [`sandboxed` - `v0.1.1+1`](#sandboxed---v0111)
 - [`sandboxed_ui_kit` - `v0.1.0+2`](#sandboxed_ui_kit---v0102)

Packages with dependency updates only:

> Packages listed below depend on other packages in this workspace that have had changes. Their versions have been incremented to bump the minimum dependency versions of the packages they depend upon in this project.

 - `sandboxed` - `v0.1.1+1`
 - `sandboxed_ui_kit` - `v0.1.0+2`

---

#### `sandboxed_core` - `v0.1.0+2`

 - **FIX**(sandboxed_core): wrap decorator in Builder to fix context issue.

#### `sandboxed_generator` - `v0.1.2`

 - **FEAT**(sandboxed_generator): improve component generation and type handling.
 - **FEAT**(sandboxed_generator): dont register Key parameters in story viewer params.


## 2025-04-25

### Changes

---

Packages with breaking changes:

 - There are no breaking changes in this release.

Packages with other changes:

 - [`sandboxed` - `v0.1.1`](#sandboxed---v011)
 - [`sandboxed_core` - `v0.1.0+1`](#sandboxed_core---v0101)
 - [`sandboxed_generator` - `v0.1.1`](#sandboxed_generator---v011)
 - [`sandboxed_ui_kit` - `v0.1.0+1`](#sandboxed_ui_kit---v0101)

---

#### `sandboxed` - `v0.1.1`

 - **FIX**: fix overflow box error.
 - **FIX**: fix element tree folder state.
 - **FEAT**: upgrade auto_route to v9.
 - **DOCS**: add documentation.

#### `sandboxed_core` - `v0.1.0+1`

 - **DOCS**: add documentation.

#### `sandboxed_generator` - `v0.1.1`

 - **FEAT**(generator): add dependency check.
 - **DOCS**: adjust readmes.
 - **DOCS**: add documentation.

#### `sandboxed_ui_kit` - `v0.1.0+1`

 - **FIX**: fix overflow box error.
 - **DOCS**: add documentation.
