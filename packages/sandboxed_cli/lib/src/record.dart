import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';

import 'assignments.dart';
import 'headless_viewer.dart';

class RecordCommand extends Command<int> {
  RecordCommand(this._projectDirectory) {
    argParser
      ..addOption('story', mandatory: true, help: 'Exact story ID to record.')
      ..addOption(
        'output',
        abbr: 'o',
        mandatory: true,
        help: 'Output MP4 file path.',
      )
      ..addOption(
        'duration',
        defaultsTo: '2000',
        valueHelp: 'ms',
        help: 'Recording duration in milliseconds, including time after steps.',
      )
      ..addOption('fps', defaultsTo: '30', help: 'Video frames per second.')
      ..addOption(
        'steps',
        valueHelp: 'file',
        help: '''
JSON array of steps from a file, or "-" for stdin.
Steps run in atMs order, before the next video frame.
Examples of each action:
{"atMs":100,"tap":{"key":"play"}}
{"atMs":200,"drag":{"target":{"point":[0.5,0.5]},"delta":[-80,0]}}
{"atMs":300,"params":{"expanded":true}}
{"atMs":400,"addons":{"theme":"Dark"}}
Targets use a string ValueKey ("key"), exact widget text ("text"), or a
normalized viewport point [x,y]. Drag deltas use logical screen pixels.''',
      )
      ..addOption(
        'target',
        help: 'Sandboxed app entry point, relative to the project directory.',
      )
      ..addOption('pixel-ratio', help: 'Override the viewport pixel ratio.');
    addStateOptions(argParser);
  }

  final Directory Function(String? path) _projectDirectory;

  @override
  String get name => 'record';

  @override
  String get description =>
      'Record a story viewport headlessly as an MP4. Requires FFmpeg with libx264.';

  @override
  Future<int> run() async {
    final options = argResults!;
    final globals = globalResults!;
    final story = options.option('story')!;
    final output = File(options.option('output')!);
    final duration = int.tryParse(options.option('duration')!);
    final fps = int.tryParse(options.option('fps')!);
    final ratioOption = options.option('pixel-ratio');
    final ratio = ratioOption == null ? null : double.tryParse(ratioOption);
    final overrides = parseStateOptions(options, usageException);

    if (options.rest.isNotEmpty || story.trim().isEmpty) {
      usageException('Specify one story with --story.');
    }

    if (!output.path.toLowerCase().endsWith('.mp4')) {
      usageException('Specify an .mp4 output path.');
    }

    if (duration == null || duration <= 0) {
      usageException('--duration requires a positive integer in milliseconds.');
    }

    if (fps == null || fps <= 0) {
      usageException('--fps requires a positive integer.');
    }

    if (ratioOption != null &&
        (ratio == null || !ratio.isFinite || ratio <= 0)) {
      usageException('Specify a positive finite pixel ratio.');
    }

    final frames =
        (duration * fps + Duration.millisecondsPerSecond - 1) ~/
        Duration.millisecondsPerSecond;
    final lastFrameMs = (frames - 1) * Duration.millisecondsPerSecond ~/ fps;
    final steps = await _readSteps(options.option('steps'), lastFrameMs);
    final project = _projectDirectory(globals.option('project'));
    final target = File.fromUri(
      project.uri.resolveUri(
        Uri.file(
          options.option('target') ??
              globals.option('target') ??
              'lib/main.dart',
        ),
      ),
    );
    await _checkFfmpeg();

    return withHeadlessViewer(
      project,
      target,
      {
        'record': story,
        'steps': steps,
        'frames': frames,
        'fps': fps,
        'pixelRatio': ratio,
        ...overrides,
      },
      (_, staging) async {
        stderr.writeln('Encoding $frames frames to ${output.path}...');
        final video = await _encode(staging, fps);
        await output.parent.create(recursive: true);
        await video.copy(output.path);
        stdout.writeln(
          globals.flag('json') ? jsonEncode(output.path) : output.path,
        );

        return 0;
      },
    );
  }

  Future<List<Object?>> _readSteps(String? path, int lastFrameMs) async {
    if (path == null) return const [];

    final source = path == '-'
        ? await stdin.transform(utf8.decoder).join()
        : await File(path).readAsString();
    final Object? decoded;

    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      usageException('Invalid --steps JSON: ${error.message}');
    }

    if (decoded is! List) {
      usageException('--steps must contain a JSON array.');
    }

    var previousMs = 0;

    for (final (index, step) in decoded.indexed) {
      final label = 'Step ${index + 1}';

      if (step is! Map || step.length != 2 || step['atMs'] is! int) {
        usageException('$label requires an integer atMs and one action.');
      }

      final atMs = step['atMs'] as int;

      if (atMs < previousMs || atMs > lastFrameMs) {
        usageException(
          '$label atMs must be between $previousMs and $lastFrameMs '
          '(the last recorded frame).',
        );
      }

      final action = step.keys.firstWhere((key) => key != 'atMs');
      final value = step[action];
      final valid = switch (action) {
        'tap' => _isTarget(value),
        'drag' =>
          value is Map &&
              value.length == 2 &&
              _isTarget(value['target']) &&
              _isPair(value['delta']),
        'params' || 'addons' => value is Map && value.isNotEmpty,
        _ => false,
      };

      if (!valid) {
        usageException('$label has an invalid "$action" action. See --help.');
      }

      previousMs = atMs;
    }

    return decoded;
  }

  bool _isTarget(Object? value) {
    if (value is! Map || value.length != 1) return false;

    final entry = value.entries.single;

    return switch (entry.key) {
      'key' || 'text' => entry.value is String,
      'point' =>
        _isPair(entry.value) &&
            (entry.value as List).every((axis) => axis > 0 && axis < 1),
      _ => false,
    };
  }

  bool _isPair(Object? value) =>
      value is List &&
      value.length == 2 &&
      value.every((axis) => axis is num && axis.isFinite);

  Future<void> _checkFfmpeg() async {
    final ProcessResult result;

    try {
      result = await Process.run(
        'ffmpeg',
        ['-hide_banner', '-h', 'encoder=libx264'],
      );
    } on ProcessException {
      throw StateError('Recording requires FFmpeg with libx264 on PATH.');
    }

    if (result.exitCode != 0 ||
        !result.stdout.toString().startsWith('Encoder libx264 ')) {
      throw StateError('Recording requires an FFmpeg build with libx264.');
    }
  }

  Future<File> _encode(Directory staging, int fps) async {
    final result = await Process.run(
      'ffmpeg',
      [
        '-loglevel',
        'error',
        '-nostdin',
        '-framerate',
        '$fps',
        '-start_number',
        '0',
        '-i',
        'frame-%d.png',
        '-vf',
        'pad=ceil(iw/2)*2:ceil(ih/2)*2',
        '-c:v',
        'libx264',
        '-pix_fmt',
        'yuv420p',
        '-movflags',
        '+faststart',
        'recording.mp4',
      ],
      workingDirectory: staging.path,
    );

    if (result.exitCode != 0) {
      throw StateError(
        'FFmpeg could not encode the recording.\n${result.stderr}',
      );
    }

    return File.fromUri(staging.uri.resolve('recording.mp4'));
  }
}
