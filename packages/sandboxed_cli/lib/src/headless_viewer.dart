import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'render_harness.dart';

Future<T> withHeadlessViewer<T>(
  Directory project,
  File target,
  Map<String, Object?> request,
  FutureOr<T> Function(Object? result, Directory staging) readResult,
) async {
  if (!target.existsSync()) {
    throw FileSystemException(
      'Sandboxed app entry point not found. Use -C to select an app project.',
      target.path,
    );
  }

  final tempRoot = Platform.isWindows
      ? Directory.fromUri(Directory.systemTemp.uri.resolve('codex/'))
      : Directory('/tmp/codex');
  await tempRoot.create(recursive: true);
  final temp = await tempRoot.createTemp('sandboxed-viewer-');

  try {
    final harness = File.fromUri(temp.uri.resolve('render_test.dart'));
    final requestFile = File.fromUri(temp.uri.resolve('request.json'));
    final recording = request.containsKey('record');
    await harness.writeAsString(
      renderHarness(target.uri, recording: recording),
    );
    await requestFile.writeAsString(jsonEncode(request));

    stderr.writeln('Starting Flutter...');

    final process = await Process.start(
      'flutter',
      [
        'test',
        '--reporter=expanded',
        '--dart-define=SANDBOXED_HEADLESS=true',
        if (recording) '--dart-define=SANDBOXED_RECORDING=true',
        harness.path,
      ],
      // Flutter keys its test compiler cache on Dart defines.
      environment: {renderRequestPathEnv: requestFile.path},
      workingDirectory: project.path,
      runInShell: Platform.isWindows,
    );
    final diagnostics = StringBuffer();
    final elapsed = Stopwatch()..start();
    var lastProgress = Duration.zero;
    const interval = Duration(seconds: 5);
    final heartbeat = Timer.periodic(interval, (_) {
      if (elapsed.elapsed - lastProgress < interval) return;

      stderr.writeln(
        'Still working (${elapsed.elapsed.inSeconds}s elapsed)...',
      );
      lastProgress = elapsed.elapsed;
    });

    Future<void> readOutput(Stream<List<int>> stream) {
      return stream
          .transform(const Utf8Decoder(allowMalformed: true))
          .transform(const LineSplitter())
          .forEach((line) {
            if (line.startsWith(renderProgressPrefix)) {
              stderr.writeln(line.substring(renderProgressPrefix.length));
              lastProgress = elapsed.elapsed;
            } else {
              diagnostics.writeln(line);
            }
          });
    }

    try {
      await Future.wait([
        readOutput(process.stdout),
        readOutput(process.stderr),
      ]);

      if (await process.exitCode != 0) {
        throw StateError('The headless viewer failed.\n$diagnostics');
      }
    } finally {
      heartbeat.cancel();
    }

    final manifest = File.fromUri(temp.uri.resolve('result.json'));
    final result = jsonDecode(await manifest.readAsString());

    return await readResult(result, temp);
  } finally {
    await temp.delete(recursive: true);
  }
}
