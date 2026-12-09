# Sandboxed CLI

Install with `dart pub global activate sandboxed_cli`; the executable is `sandboxed`. Run it from the viewer app (the package whose `lib/main.dart` runs `Sandboxed`) or pass `-C <dir>`. Every command documents its flags under `sandboxed <command> --help`.

## Pick a mode

- **Headless**: `render` and `record` boot the viewer inside `flutter test`. They need no running app or device, so they are the default for checking a story you just wrote. Viewer commands (`list`, `show`, `params`, ...) also fall back to headless when no live viewer is found, one Flutter boot per call.
- **Live**: `sandboxed run` launches a debug viewer with CLI access and records its endpoint in `.dart_tool/sandboxed-viewer.json`. Later viewer commands in the same project drive that window, which suits multi-step inspection and showing the user a state. A viewer started with plain `flutter run` is invisible to the CLI.

## Check a story

1. `sandboxed generate` if story files or getters changed.
2. `sandboxed render --list` prints story IDs. Copy IDs from this output; they are not the display names.
3. `sandboxed render --story <id> -o /tmp/story.png`, then look at the PNG. Use `--group <id-or-prefix>` with `--output-dir` for a whole component or module.
4. Exercise states with `--param NAME=JSON`, `--addon ID=JSON`, `--setting NAME=JSON`. Values are JSON, so strings need inner quotes: `--param 'title="Long title"'`.

The story is green when the PNG shows the intended widget in every state you set, with no Flutter error screen.

## Record motion

`sandboxed record --story <id> -o out.mp4 --duration 3000 --steps steps.json` needs FFmpeg with libx264. Steps are a JSON array of timed actions; `sandboxed record --help` lists every action shape (`tap`, `drag`, `params`, `addons`). Tap targets resolve by string `ValueKey`, so give interactive widgets keys in the story when you plan to record them.

## Drive a live viewer

- `list` / `search <query>` / `show <id>`: browse the catalog; add `--json` for machine-readable output.
- `open <id | deep link>`, `link`: navigate, and print a shareable deep link.
- `params`, `addons`, `settings`: inspect with no flags, change with `--set NAME=JSON`. `params --reset` and `addons --reset <id>` restore defaults.
- `pan --x --y --zoom` (or `--reset`) moves the story; `reload` rebuilds it.
- `screenshot -o file.png`: capture the current story viewport.
