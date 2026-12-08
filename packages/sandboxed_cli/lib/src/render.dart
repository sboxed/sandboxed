import 'dart:convert';
import 'dart:io';

import 'package:args/command_runner.dart';

import 'assignments.dart';
import 'headless_viewer.dart';

class RenderCommand extends Command<int> {
  RenderCommand(this._projectDirectory) {
    argParser
      ..addMultiOption(
        'story',
        splitCommas: false,
        help: 'Exact story ID. Repeat to render multiple stories.',
      )
      ..addMultiOption(
        'group',
        splitCommas: false,
        help: 'Catalog group ID or path prefix. Repeat to render more groups.',
      )
      ..addMultiOption(
        'param',
        splitCommas: false,
        help: 'Set a story parameter as NAME=JSON. Repeat for more parameters.',
      )
      ..addMultiOption(
        'addon',
        splitCommas: false,
        help: 'Set addon state as ID=JSON. Repeat for more addons.',
      )
      ..addMultiOption(
        'setting',
        splitCommas: false,
        help: 'Set a viewer setting as NAME=JSON. Repeat for more settings.',
      )
      ..addFlag(
        'list',
        negatable: false,
        help: 'List the story IDs available to render.',
      )
      ..addOption('output', abbr: 'o', help: 'PNG path for a single story.')
      ..addOption('output-dir', help: 'Directory for the rendered PNG files.')
      ..addOption(
        'target',
        help: 'Sandboxed app entry point, relative to the project directory.',
      )
      ..addOption('pixel-ratio', help: 'Override the screenshot pixel ratio.');
  }

  final Directory Function(String? path) _projectDirectory;

  @override
  String get name => 'render';

  @override
  String get description =>
      'Render stories to PNGs without a running viewer or VM service.';

  @override
  Future<int> run() async {
    final options = argResults!;
    final stories = options.multiOption('story');
    final groups = options.multiOption('group');
    final list = options.flag('list');
    final output = options.option('output');
    final outputDir = options.option('output-dir');
    final overrides = {
      for (final name in ['param', 'addon', 'setting'])
        name: parseAssignments(options.multiOption(name), usageException),
    };

    if (options.rest.isNotEmpty) {
      usageException('Specify stories with --story or --group.');
    }

    if (list && (stories.isNotEmpty || groups.isNotEmpty)) {
      usageException('Use --list on its own to discover story IDs.');
    }

    if (list && overrides.values.any((values) => values.isNotEmpty)) {
      usageException('State overrides require --story or --group.');
    }

    if (!list && stories.isEmpty && groups.isEmpty) {
      usageException('Specify --story, --group, or --list.');
    }

    if (output != null &&
        (outputDir != null ||
            list ||
            stories.length != 1 ||
            groups.isNotEmpty)) {
      usageException(
        'Use --output for one story or --output-dir for multiple stories.',
      );
    }

    if (list && outputDir != null) {
      usageException('Use --output-dir when rendering PNG files.');
    }

    double? ratio;

    if (options.option('pixel-ratio') case final value?) {
      ratio = double.tryParse(value);

      if (ratio == null || !ratio.isFinite || ratio <= 0) {
        usageException('Specify a positive finite pixel ratio.');
      }
    }

    final project = _projectDirectory(globalResults!.option('project'));
    final target = File.fromUri(
      project.uri.resolveUri(
        Uri.file(
          options.option('target') ??
              globalResults!.option('target') ??
              'lib/main.dart',
        ),
      ),
    );

    return withHeadlessViewer(
      project,
      target,
      {
        'stories': stories,
        'groups': groups,
        'list': list,
        'pixelRatio': ratio,
        ...overrides,
      },
      (result, temp) async {
        final stories = (result as List).cast<String>();

        if (list) {
          _print(stories);

          return 0;
        }

        final destination = output ?? outputDir ?? 'screenshots';
        stderr.writeln('Saving ${stories.length} PNGs to $destination...');

        final files = await _save(
          stories,
          temp,
          output: output,
          outputDir: outputDir,
        );
        _print(files);

        return 0;
      },
    );
  }

  Future<List<String>> _save(
    List<String> stories,
    Directory temp, {
    String? output,
    String? outputDir,
  }) async {
    final directory = Directory(outputDir ?? 'screenshots');
    final paths = <String>[];
    final usedNames = <String>{};

    if (output == null) await directory.create(recursive: true);

    for (final (index, id) in stories.indexed) {
      final name = id
          .toLowerCase()
          .replaceAll(RegExp('[^a-z0-9_-]+'), '-')
          .replaceAll(RegExp(r'^-+|-+$'), '');
      final base = name.isEmpty ? 'story' : name;
      var filename = '$base.png';

      for (var suffix = 2; !usedNames.add(filename); suffix++) {
        filename = '$base-$suffix.png';
      }

      final destination =
          output ?? File.fromUri(directory.uri.resolve(filename)).path;
      final staged = File.fromUri(temp.uri.resolve('$index.png'));
      await staged.copy(destination);
      paths.add(destination);
    }

    return paths;
  }

  void _print(List<String> values) {
    if (globalResults!.flag('json')) {
      stdout.writeln(jsonEncode(values));
    } else {
      stdout.writeln(values.join('\n'));
    }
  }
}
