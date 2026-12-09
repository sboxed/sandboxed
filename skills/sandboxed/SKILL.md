---
name: sandboxed
description: Write and verify Flutter widget stories with Sandboxed (`sandboxed`, `sandboxed_core`, `sandboxed_generator`, `sandboxed_cli`). Use when adding or editing `*.stories.dart` files, `Meta`/`Story`/`Decorator`/`Config` definitions or story params, setting up a Sandboxed viewer app, or rendering, recording, and inspecting stories with the `sandboxed` CLI.
---

# Sandboxed

Sandboxed is a Storybook-style catalog for Flutter widgets. Stories live next to the widgets they cover; `sandboxed_generator` collects them into `components.g.dart`, which the viewer app passes to `Sandboxed`.

## Story files

- One `<widget>.stories.dart` file per component. The generator only reads files with the `.stories.dart` suffix, in the viewer package and all of its dependencies, so stories in a widget package show up in a separate viewer app.
- Declare top-level **getters**, never variables or functions: exactly one `Meta get meta`, and one `Story get $Name` per story. The `$` prefix is what marks a story.
- Story packages depend on `sandboxed_core` only. The viewer app adds `sandboxed`, plus `sandboxed_generator` and `build_runner` as dev dependencies.

```dart
import 'package:flutter/material.dart';
import 'package:sandboxed_core/sandboxed_core.dart';

import 'button.dart';

Meta get meta => Meta<Button>(
  module: 'Buttons', // sidebar path, "A / B" nests
  tags: ['input'],
  decorators: [
    Decorator((context, story) => Padding(padding: const EdgeInsets.all(16), child: story)),
  ],
);

Story get $Primary => Story(
  name: 'Primary',
  builder: (context, params) => Button(
    text: params.string('text').required('Save'),
    color: params.color('color').required(Colors.blue),
    size: params.single('size', ButtonSize.values).required(ButtonSize.medium),
    icon: params.boolean('has_icon').required(false) ? const Icon(Icons.check) : null,
  ),
);

// No builder: the generator calls the widget's default constructor and
// derives params from its parameters.
Story get $Default => Story();
```

## Params

Read every value the viewer should control from `params`; each call registers an editor in the Params panel.

- Finish each param with `.required(value)` or `.optional([value])`. Use one form per param ID across a story; switching forms throws or warns.
- Param IDs are the public contract for deep links and CLI `--param NAME=JSON`. Keep them stable and snake_case.
- Builders: `string(id, maxLines:)`, `integer`, `number`, `boolean`, `datetime`, `duration`, `color`, `align`, `padding`, `gradient`, `textStyle`, `single(id, values)`, `multi(id, values)`. Chain `.slider(...)` on `integer`/`number` and `.segmented()` on `single`/`multi` for other editors.
- `Story(params: {...})` presets initial values for that story only.

## Other definitions

- `Meta` also takes `name`, `documentation: [DocumentEntry(name:, content:)]` for markdown docs, and `parameters` for static flags such as `{'golden': true}`. A `<widget>.mdx` file beside the story file is attached as documentation automatically.
- `Story` also takes `decorators`, `tags`, and `order`.
- Tags prefixed with `!` opt a component or story out of an inherited tag.
- `Config get config => Config(module: 'UI Kit');` in exactly `lib/stories/config.dart` sets the default module for every story in that package.

## Regenerate

Run the generator after adding, renaming, or removing a story file, a `Meta`, or a `Story` getter. Edits inside existing builders only need hot reload.

```bash
sandboxed generate            # or: dart run build_runner build
```

Generation is green when `lib/components.g.dart` in the viewer app contains the new story and `flutter analyze` passes.

## Viewer app

```dart
import 'package:flutter/material.dart';
import 'package:sandboxed/sandboxed.dart';

import 'components.g.dart';

void main() => runApp(Sandboxed(components: components, addons: [/* ThemeAddon, ViewportAddon, ... */]));
```

Generator options go in the viewer's `build.yaml` under `targets.$default.builders.sandboxed_generator:sandboxed_generator.options` (`output_path`, `packages_module_name`).

## Verify with the CLI

To see a story, list story IDs, render PNGs, record MP4s, or drive a running viewer, read [cli.md](cli.md).
