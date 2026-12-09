# Sandboxed CLI

Install with `dart pub global activate sandboxed_cli`; the executable is `sandboxed`. Run it from the viewer app (the package whose `lib/main.dart` runs `Sandboxed`) or pass `-C <dir>`. Every command documents its flags under `sandboxed <command> --help`.

## Pick a mode

- **Headless**: `render` and `record` boot the viewer inside `flutter test`. They need no running app or device, so they are the default for checking a story you just wrote. Viewer commands (`list`, `show`, `params`, ...) also fall back to headless when no live viewer is found, one Flutter boot per call.
- **Live**: `sandboxed run` launches a debug viewer with CLI access and records its endpoint in `.dart_tool/sandboxed-viewer.json`. Later viewer commands in the same project drive that window, which suits multi-step inspection and showing the user a state. A viewer started with plain `flutter run` is invisible to the CLI.

## Check a story

1. `sandboxed generate` if story files or getters changed.
2. `sandboxed render --list` prints story IDs. Copy IDs from this output; they are not the display names.
3. `sandboxed render --story <id> -o story.png`, then look at the PNG. Use `--group <id-or-prefix>` with `--output-dir` for a whole component or module.
4. Exercise states with `--param NAME=JSON`, `--addon ID=JSON`, `--setting NAME=JSON`. Values are JSON, so strings need inner quotes: `--param 'title="Long title"'`.

The story is green when the PNG shows the intended widget in every state you set, with no Flutter error screen.

Headless captures preserve soft shadows. PNG captures keep the story's alpha by default. Add `--composited` to `render` or `screenshot` when a backdrop filter samples the viewer behind the story. This captures the composited scene within the viewport.

## Record motion

`sandboxed record --story <id> -o out.mp4 --duration 3000 --steps steps.json` records a three-second clip. It requires FFmpeg on PATH. Choose the output for the intended use.

- Use `.mp4` for lossless RGB via `libx264rgb`. MP4 includes the composited viewer background.
- Use `.mov` for lossless RGBA via the PNG encoder. This captures the story in isolation and preserves alpha.
- Use `--compatible` with `.mp4` for wider playback support. This uses `libx264` with 4:2:0 chroma subsampling.

`--steps` takes a JSON array from a file, or `-` for stdin. Each step is exactly `{ "atMs": <int>, "<action>": <payload> }`. `atMs` is non-decreasing and must stay within the last recorded frame (`(frames-1)*1000/fps`). Steps run in order, before the next video frame. Leave enough time after the last step to capture the resulting animation. Omit `--steps` to record motion that starts on mount.

Actions:

```json
{"atMs":100,"tap":{"key":"play"}}
{"atMs":150,"tap":{"text":"Continue"}}
{"atMs":200,"tap":{"point":[0.5,0.5]}}
{"atMs":250,"drag":{"target":{"key":"slider"},"delta":[-80,0]}}
{"atMs":300,"params":{"expanded":true,"title":"Hi"}}
{"atMs":400,"addons":{"theme":"Dark"}}
```

- Targets for `tap` / `drag.target` are one of: `{"key":"<string ValueKey>"}`, `{"text":"<exact visible text>"}`, or `{"point":[x,y]}` with both axes in `(0,1)` relative to the story viewport.
- `drag.delta` is `[dx,dy]` in logical screen pixels.
- `params` / `addons` values are JSON maps of the same shape as CLI `--param` / `--addon` overrides.
- For key targets, give interactive widgets a string `ValueKey` in the story.

## Drive a live viewer

- `list` / `search <query>` / `show <id>`: browse the catalog; add `--json` for machine-readable output.
- `open <id | deep link>`, `link`: navigate, and print a shareable deep link.
- `params`, `addons`, `settings`: inspect with no flags, change with `--set NAME=JSON`. `params --reset` and `addons --reset <id>` restore defaults.
- `pan --x --y --zoom` (or `--reset`) moves the story; `reload` rebuilds it.
- `screenshot -o file.png`: capture the current story viewport.
