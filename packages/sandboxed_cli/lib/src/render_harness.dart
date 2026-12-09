import 'dart:convert';

import 'record_harness.dart';

const renderProgressPrefix = '[sandboxed-render] ';
const renderRequestPathEnv = 'SANDBOXED_RENDER_REQUEST_PATH';

String renderHarness(Uri target, {required bool recording}) {
  final importUri = jsonEncode(target.toString()).replaceAll(r'$', r'\$');
  final prefix = jsonEncode(renderProgressPrefix);
  final requestPathEnv = jsonEncode(renderRequestPathEnv);

  return '''
import $importUri as app;
${recording ? recordHarnessImports : ''}
$_body
${recording ? recordHarness : _render}
const _progressPrefix = $prefix;
const _requestPathEnv = $requestPathEnv;
''';
}

const _body = r'''
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart' show Widget;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sandboxed/src/cli/cli_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CaptureBinding extends AutomatedTestWidgetsFlutterBinding {
  Zone? _startupTestZone;

  @override
  bool get disableShadows => false;

  Future<bool> startApp() async {
    _startupTestZone = Zone.current;

    try {
      final started = await super.runAsync(() async {
        await Future<void>.sync(app.main);

        return true;
      });

      return started ?? false;
    } finally {
      _startupTestZone = null;
    }
  }

  @override
  Future<T?> runAsync<T>(Future<T> Function() callback) {
    if (_startupTestZone != null) {
      // Some targets already use runAsync to perform startup I/O.
      return Future<T>.sync(callback);
    }

    return super.runAsync(callback);
  }

  // Keep the widget tree and frames on the test clock while main does real I/O.
  @override
  void scheduleAttachRootWidget(Widget rootWidget) {
    (_startupTestZone ?? Zone.current).run(
      () => super.scheduleAttachRootWidget(rootWidget),
    );
  }

  @override
  void scheduleWarmUpFrame() {
    (_startupTestZone ?? Zone.current).run(super.scheduleWarmUpFrame);
  }
}

void main() {
  final binding = _CaptureBinding();

  testWidgets('run Sandboxed headlessly', (tester) async {
    final requestFile = File(Platform.environment[_requestPathEnv]!);
    final request =
        jsonDecode(requestFile.readAsStringSync()) as Map<String, dynamic>;
    final output = requestFile.parent.uri;

    print('${_progressPrefix}Loading the story catalog...');
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;

    // runAsync reports startup exceptions to the test framework.
    if (!await binding.startApp()) return;

    await tester.pump();
    await tester.pump();

    final viewer = activeCliSession;

    if (viewer == null) {
      throw StateError('The app entry point did not mount a Sandboxed viewer.');
    }

    final result = await _runRequest(
      tester,
      viewer,
      request: request,
      output: output,
    );
    File.fromUri(output.resolve('result.json')).writeAsStringSync(
      jsonEncode(result),
    );
  }, timeout: const Timeout(Duration(minutes: 5)));
}

Future<String> _openStory(
  WidgetTester tester,
  SandboxedCliSession viewer,
  String story, {
  required Map<String, dynamic> params,
  required Map<String, dynamic> addons,
}) async {
  final route = Uri.parse(await viewer.execute('open', {'id': story}) as String);
  final id = route.queryParameters['path'];

  if (route.path != '/story' || id == null) {
    throw ArgumentError.value(story, 'story', 'Expected a story ID');
  }

  if (addons.isNotEmpty) {
    await viewer.execute('addons', {'values': addons, 'reset': <String>[]});
  }

  if (params.isNotEmpty) {
    await tester.pump();
    await viewer.execute('params', {'values': params});
  }

  return id;
}
''';

const _render = r'''
Future<Object?> _runRequest(
  WidgetTester tester,
  SandboxedCliSession viewer, {
  required Map<String, dynamic> request,
  required Uri output,
}) async {
  if (request['command'] case final String command) {
    return _runCommand(
      tester,
      viewer,
      command,
      request['arguments'] as Map<String, dynamic>,
    );
  }

  final available = viewer.renderableStoryIds().toSet();
  final selected = <String>{};

  if (request['list'] == true) {
    selected.addAll(available);
    print('${_progressPrefix}Found ${selected.length} stories.');
  } else {
    for (final id in (request['stories'] as List).cast<String>()) {
      if (!available.contains(id)) {
        throw ArgumentError.value(id, 'story', 'Unknown story ID. Use --list.');
      }

      selected.add(id);
    }

    for (final group in (request['groups'] as List).cast<String>()) {
      final prefix = group.replaceFirst(RegExp(r'/+$'), '');
      final matches = available
          .where((id) => id == prefix || id.startsWith('$prefix/'))
          .toList();

      if (matches.isEmpty) {
        throw ArgumentError.value(group, 'group', 'No stories match this group');
      }

      selected.addAll(matches);
    }

    final settings = request['setting'] as Map<String, dynamic>;

    if (settings.isNotEmpty) {
      await viewer.execute('settings', {'values': settings});
    }

    for (final (index, id) in selected.indexed) {
      print(
        '${_progressPrefix}Rendering story ${index + 1}/${selected.length} ($id)',
      );
      final png = await _capture(
        tester,
        viewer,
        id,
        ratio: (request['pixelRatio'] as num?)?.toDouble(),
        trimTransparent: request['composited'] != true,
        composited: request['composited'] == true,
        params: request['param'] as Map<String, dynamic>,
        addons: request['addon'] as Map<String, dynamic>,
      );
      File.fromUri(output.resolve('$index.png')).writeAsBytesSync(png);
    }
  }

  return selected.toList();
}

Future<Object?> _runCommand(
  WidgetTester tester,
  SandboxedCliSession viewer,
  String command,
  Map<String, dynamic> arguments,
) async {
  if (command == 'screenshot') {
    final story = arguments['story'] as String?;

    if (story == null) {
      throw ArgumentError('Provide --story for a headless screenshot.');
    }

    final png = await _capture(
      tester,
      viewer,
      story,
      ratio: (arguments['pixelRatio'] as num?)?.toDouble(),
      composited: arguments['composited'] == true,
    );

    return base64Encode(png);
  }

  if (arguments.remove('story') case final String story) {
    await viewer.execute('open', {'id': story});
    await tester.pump();
  }

  return viewer.execute(command, arguments);
}

Future<List<int>> _capture(
  WidgetTester tester,
  SandboxedCliSession viewer,
  String story, {
  double? ratio,
  bool trimTransparent = false,
  bool composited = false,
  Map<String, dynamic> params = const {},
  Map<String, dynamic> addons = const {},
}) async {
  final id = await _openStory(
    tester,
    viewer,
    story,
    params: params,
    addons: addons,
  );

  for (var frame = 0; frame < 16; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
  }

  return (await tester.runAsync(
    () => viewer.captureStoryFrame(
      id,
      pixelRatio: ratio,
      trimTransparent: trimTransparent,
      includeBackground: composited,
    ),
  ))!;
}
''';
