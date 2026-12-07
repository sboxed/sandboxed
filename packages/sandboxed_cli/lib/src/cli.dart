import 'dart:convert';
import 'dart:io';

import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:sandboxed_cli/src/client.dart';
import 'package:sandboxed_cli/src/headless_viewer.dart';
import 'package:sandboxed_cli/src/local_viewer.dart';
import 'package:sandboxed_cli/src/render.dart';

const _version = '0.2.1'; // x-release-please-version

class SandboxedCli extends CommandRunner<int> {
  SandboxedCli()
    : super(
        'sandboxed',
        'Generate, preview, inspect, and test Flutter widget stories.',
      ) {
    argParser
      ..addFlag('version', negatable: false, help: 'Print the CLI version.')
      ..addOption(
        'project',
        abbr: 'C',
        help: 'Flutter project directory. Defaults to the nearest pubspec.',
      )
      ..addOption(
        'service',
        help: 'Explicit Dart VM service override for a remote viewer.',
      )
      ..addFlag(
        'json',
        negatable: false,
        help: 'Print viewer results as JSON.',
      )
      ..addOption(
        'target',
        help: 'App entry point for headless viewer commands (default lib/main.dart).',
      );

    addCommand(
      _ProjectCommand('generate', 'Build the generated story catalog.'),
    );
    addCommand(
      _ProjectCommand('run', 'Launch a debug viewer with CLI access.'),
    );
    addCommand(
      _ProjectCommand('build', 'Build the viewer for a Flutter target.'),
    );
    addCommand(
      _ProjectCommand('test', 'Run Flutter tests, including goldens.'),
    );
    addCommand(
      _ViewerCommand('list', 'List components, stories, and documents.'),
    );
    addCommand(
      _ViewerCommand('search', 'Search catalog names, paths, and tags.'),
    );
    addCommand(_ViewerCommand('show', 'Show catalog entry details by ID.'));
    addCommand(
      _ViewerCommand('open', 'Open a story, document, or viewer route.'),
    );
    addCommand(
      _ViewerCommand('link', 'Print a deep link to the current view.'),
    );
    addCommand(
      _ViewerCommand('params', 'Inspect, set, or reset story parameters.'),
    );
    addCommand(
      _ViewerCommand('addons', 'Inspect, configure, or reset addons.'),
    );
    addCommand(
      _ViewerCommand('pan', 'Inspect or change the story pan and zoom.'),
    );
    addCommand(
      _ViewerCommand('settings', 'Inspect or update viewer settings.'),
    );
    addCommand(_ViewerCommand('reload', 'Rebuild the selected story.'));
    addCommand(RenderCommand(_projectDirectory));
    addCommand(
      _ViewerCommand('screenshot', 'Save the story viewport as a PNG.'),
    );
  }

  @override
  Future<int?> runCommand(ArgResults topLevelResults) async {
    if (topLevelResults.flag('version')) {
      stdout.writeln(_version);
      return 0;
    }

    return super.runCommand(topLevelResults);
  }
}

class _ProjectCommand extends Command<int> {
  @override
  final String name;

  @override
  final String description;

  _ProjectCommand(this.name, this.description) {
    if (name == 'generate') {
      argParser
        ..addFlag('watch', negatable: false, help: 'Regenerate on changes.')
        ..addFlag('clean', negatable: false, help: 'Clean generated outputs.');
    }
  }

  @override
  String get invocation =>
      'sandboxed $name ${name == 'build' ? '<target> ' : ''}[-- <arguments>]';

  @override
  Future<int> run() async {
    final options = argResults!;
    final extra = options.rest;

    if (name == 'build' && extra.isEmpty) {
      usageException('Specify a Flutter build target, such as web.');
    }

    if (name == 'generate' && options.flag('watch') && options.flag('clean')) {
      usageException('Use either --watch or --clean.');
    }

    final command = switch (name) {
      'run' => ['run', '--debug', '--dart-define=SANDBOXED_CLI=true'],
      'generate' => [
        'run',
        'build_runner',
        if (options.flag('watch'))
          'watch'
        else if (options.flag('clean'))
          'clean'
        else
          'build',
      ],
      _ => [name],
    };

    final project = _projectDirectory(globalResults!.option('project'));
    final process = await Process.start(
      name == 'generate' ? 'dart' : 'flutter',
      [...command, ...extra],
      environment: name == 'run'
          ? {viewerEndpointEnv: viewerEndpoint(project).path}
          : null,
      workingDirectory: project.path,
      mode: ProcessStartMode.inheritStdio,
      runInShell: Platform.isWindows,
    );

    return process.exitCode;
  }
}

Directory _projectDirectory(String? path) {
  var directory = path == null ? Directory.current : Directory(path).absolute;

  while (true) {
    if (File.fromUri(directory.uri.resolve('pubspec.yaml')).existsSync()) {
      return directory;
    }

    if (path != null || directory.parent.path == directory.path) break;

    directory = directory.parent;
  }

  throw FileSystemException('No pubspec.yaml found', path ?? directory.path);
}

class _ViewerCommand extends Command<int> {
  @override
  final String name;

  @override
  final String description;

  _ViewerCommand(this.name, this.description) {
    switch (name) {
      case 'list':
      case 'search':
        argParser
          ..addOption(
            'type',
            allowed: ['component', 'story', 'document'],
            help: 'Filter by entry type.',
          )
          ..addMultiOption('tag', help: 'Require the listed tags.');
      case 'open':
        argParser
          ..addOption('params', help: 'Story parameter query from a deep link.')
          ..addOption('global', help: 'Addon state query from a deep link.');
      case 'link':
        argParser.addOption('base', help: 'Public viewer origin, if deployed.');
      case 'params':
        argParser
          ..addOption('story', help: 'Select a story before inspecting params.')
          ..addMultiOption(
            'set',
            splitCommas: false,
            help: 'Set NAME=JSON. Repeat for multiple parameters.',
          )
          ..addFlag('reset', negatable: false, help: 'Reset story parameters.');
      case 'addons':
      case 'settings':
        argParser.addMultiOption(
          'set',
          splitCommas: false,
          help: 'Set NAME=JSON. Repeat for multiple values.',
        );

        if (name == 'addons') {
          argParser.addMultiOption(
            'reset',
            help: 'Reset the specified addons.',
          );
        }
      case 'reload':
        argParser.addOption('story', help: 'Select a story before reloading.');
      case 'pan':
        argParser
          ..addOption('story', help: 'Select a story before panning.')
          ..addOption('x', help: 'Horizontal translation in logical pixels.')
          ..addOption('y', help: 'Vertical translation in logical pixels.')
          ..addOption('zoom', help: 'Story scale factor.')
          ..addFlag(
            'reset',
            negatable: false,
            help: 'Reset the story transform.',
          );
      case 'screenshot':
        argParser
          ..addOption('story', help: 'Select a story before capturing it.')
          ..addOption(
            'output',
            abbr: 'o',
            mandatory: true,
            help: 'PNG file path.',
          )
          ..addOption(
            'pixel-ratio',
            help: 'Override the viewport pixel ratio.',
          );
    }
  }

  @override
  String get invocation => switch (name) {
    'search' => 'sandboxed search <query>',
    'show' => 'sandboxed show <id>',
    'open' => 'sandboxed open <id | deep link | /settings | /nothing>',
    _ => super.invocation,
  };

  @override
  Future<int> run() async {
    final options = argResults!;
    final positionals = options.rest;
    final expected = ['search', 'show', 'open'].contains(name) ? 1 : 0;

    if (positionals.length != expected) {
      usageException(
        expected == 1 ? 'Provide one argument.' : 'Unexpected arguments.',
      );
    }

    final address =
        globalResults!.option('service') ??
        Platform.environment['SANDBOXED_VM_SERVICE'];

    final arguments = <String, Object?>{};
    String? output;
    Uri? base;

    switch (name) {
      case 'list':
      case 'search':
        arguments.addAll({
          'query': positionals.firstOrNull,
          'type': options.option('type'),
          'tags': options.multiOption('tag'),
        });
      case 'show':
      case 'open':
        arguments['id'] = positionals.single;

        if (name == 'open') {
          arguments['params'] = options.option('params');
          arguments['global'] = options.option('global');
        }
      case 'link':
        if (options.option('base') case final value?) {
          base = Uri.tryParse(value);

          if (base == null ||
              !const {'http', 'https'}.contains(base.scheme) ||
              base.host.isEmpty) {
            usageException('Specify an HTTP or HTTPS viewer origin.');
          }
        }
      case 'params':
        arguments['story'] = options.option('story');
        arguments['reset'] = options.flag('reset');
        arguments['values'] = _assignments(options);
      case 'addons':
      case 'settings':
        arguments['values'] = _assignments(options);

        if (name == 'addons') {
          arguments['reset'] = options.multiOption('reset');
        }
      case 'reload':
        arguments['story'] = options.option('story');
      case 'pan':
        arguments['story'] = options.option('story');
        arguments['reset'] = options.flag('reset');

        for (final axis in ['x', 'y', 'zoom']) {
          if (options.option(axis) case final value?) {
            final number = double.tryParse(value);

            if (number == null || !number.isFinite) {
              usageException('--$axis requires a finite number.');
            }

            arguments[axis] = number;
          }
        }
      case 'screenshot':
        output = options.option('output')!;
        arguments['story'] = options.option('story');

        if (options.option('pixel-ratio') case final value?) {
          final ratio = double.tryParse(value);

          if (ratio == null || !ratio.isFinite || ratio <= 0) {
            usageException('Specify a positive finite pixel ratio.');
          }

          arguments['pixelRatio'] = ratio;
        }
    }

    var result = address != null && address.isNotEmpty
        ? await callViewer(address, name, arguments)
        : await _callLocal(arguments);

    if (output != null) {
      final file = File(output);
      await file.writeAsBytes(base64Decode(result as String));
      result = file.path;
    } else if (base != null) {
      result = base.resolve(result as String).toString();
    }

    _printResult(result, globalResults!.flag('json'));

    return 0;
  }

  Future<Object?> _callLocal(Map<String, Object?> arguments) async {
    final globals = globalResults!;
    final project = _projectDirectory(globals.option('project'));
    final targetOption = globals.option('target');
    final viewer = targetOption == null
        ? await LocalViewer.discover(project)
        : null;

    if (viewer != null) return viewer.call(name, arguments);

    final target = File.fromUri(
      project.uri.resolveUri(Uri.file(targetOption ?? 'lib/main.dart')),
    );

    return withHeadlessViewer(
      project,
      target,
      {'command': name, 'arguments': arguments},
      (result, _) => result,
    );
  }

  Map<String, Object?> _assignments(ArgResults options) {
    final values = <String, Object?>{};

    for (final assignment in options.multiOption('set')) {
      final separator = assignment.indexOf('=');

      if (separator <= 0) {
        usageException('Expected NAME=JSON, got $assignment.');
      }

      final name = assignment.substring(0, separator);

      try {
        values[name] = jsonDecode(assignment.substring(separator + 1));
      } on FormatException {
        usageException('Invalid JSON for $name.');
      }
    }

    return values;
  }

  void _printResult(Object? result, bool json) {
    if (json) {
      stdout.writeln(jsonEncode(result));
    } else if (result case final String text) {
      stdout.writeln(text);
    } else if (result is List && (name == 'list' || name == 'search')) {
      for (final entry in result.cast<Map<String, dynamic>>()) {
        stdout.writeln(
          "${entry['type']}\t${entry['id']}\t${entry['tags'].join(', ')}",
        );
      }
    } else {
      stdout.writeln(const JsonEncoder.withIndent('  ').convert(result));
    }
  }
}
