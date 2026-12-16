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

## 0.1.9+2

 - **REFACTOR**(riverpod): remove provider codegen.

## 0.1.9+1

 - **FIX**: replace sboxed.dev links with sboxed.com in pubspec files.

## 0.1.9

 - **REFACTOR**: replace auto_route with custom routing implementation.
 - **FEAT**: implement TextStyle showcase and editor components.

## 0.1.8

 - **REFACTOR**: update element imports and adjust OverlayPortal usage in UI components.
 - **FIX**: fix sandboxed theme is not built if custom theme provided.
 - **FIX**: change default params addon order.
 - **FIX**(addons): fix viewport addon editor not updating.
 - **FEAT**: add Justfile and generate commands for sandboxed packages and apps.

## 0.1.7+2

 - **FIX**(explorer): fix components and modules are shuffled.

## 0.1.7+1

 - **FIX**(panels): fix panels not visible in initial settings state.

## 0.1.7

 - **FEAT**(layout): introduce panel addons, add right and bottom panel support.
 - **FEAT**(addons): add time dilation addon.
 - **FEAT**: add component and story order field for sorting nodes in tree.

## 0.1.6

 - **REFACTOR**: fix all warnings.
 - **FEAT**: restore iterable type from hint value if provided.

## 0.1.5

 - **FIX**: fix splitted theme addon error in apps without theme.
 - **FEAT**(settings): add feature flags to settings page.
 - **FEAT**(explorer): support dense tree mode.

## 0.1.4+1

 - **DOCS**: ignore LICENSE.md in pub.
 - **DOCS**: symlink license files.
 - **DOCS**: rename license files.

## 0.1.4

 - **FEAT**(params): add edge insets param editor.
 - **FEAT**: add interface scale setting.
 - **FEAT**: rewrite param system to be extensible.
 - **DOCS**: update license terms.

## 0.1.3

 - **FEAT**(generator): update code generator to new analyzer.

## 0.1.2+6

 - **FIX**(deps): remove custom_lint dependency.

## 0.1.2+5

 - Update a dependency to the latest release.

## 0.1.2+4

 - **REFACTOR**: regenerate code.
 - **FIX**: migrate from deprecations.
 - **DOCS**: update README.

## 0.1.2+3

 - **FIX**(sandboxed): fix table error on web.

## 0.1.2+2

 - **REFACTOR**: remove wip widget.
 - **DOCS**: update logo resolution.

## 0.1.2+1

 - **DOCS**: fix links in readme.

## 0.1.2

 - **FEAT**(sandboxed_core): enhance dynamic parameter handling and default value resolution.

## 0.1.1+1

 - Update a dependency to the latest release.

## 0.1.1

 - **FIX**: fix overflow box error.
 - **FIX**: fix element tree folder state.
 - **FEAT**: upgrade auto_route to v9.
 - **DOCS**: add documentation.

## 0.1.0

* Initial unstable release
