const recordHarnessImports = '''
import 'package:flutter/rendering.dart' show RenderBox;
import 'package:flutter/widgets.dart' show Offset, ValueKey;
''';

const recordHarness = r'''
Future<Object?> _runRequest(
  WidgetTester tester,
  SandboxedCliSession viewer, {
  required Map<String, dynamic> request,
  required Uri output,
}) async {
  final story = request['record'] as String;
  final settings = request['setting'] as Map<String, dynamic>;
  final params = request['param'] as Map<String, dynamic>;
  final steps = (request['steps'] as List).cast<Map<String, dynamic>>();
  final frames = request['frames'] as int;
  final fps = request['fps'] as int;
  final ratio = (request['pixelRatio'] as num?)?.toDouble();
  final composited = request['composited'] == true;

  if (settings.isNotEmpty) {
    await viewer.execute('settings', {'values': settings});
  }

  final id = await _openStory(
    tester,
    viewer,
    story,
    params: params,
    addons: request['addon'] as Map<String, dynamic>,
  );
  final viewport = find.byKey(cliViewportKey(id));

  if (params.isNotEmpty) {
    // Let ParamStorage notify listeners before mounting the story for recording.
    tester.binding.scheduleFrame();
    await tester.pump();
    await viewer.execute('reload', {});
  }

  await tester.pump();
  print('${_progressPrefix}Recording $frames frames of $id at $fps fps...');

  var elapsed = Duration.zero;
  var stepIndex = 0;

  for (var frame = 0; frame < frames; frame++) {
    final frameTime = Duration(
      microseconds: frame * Duration.microsecondsPerSecond ~/ fps,
    );

    while (stepIndex < steps.length) {
      final step = steps[stepIndex];
      final atMs = step['atMs'] as int;
      final stepTime = Duration(milliseconds: atMs);

      if (stepTime > frameTime) break;

      if (stepTime > elapsed) {
        await tester.pump(stepTime - elapsed);
        elapsed = stepTime;
      }

      try {
        await _applyStep(
          tester,
          viewer,
          viewport,
          step,
        );
      } catch (error) {
        throw StateError('Step ${stepIndex + 1} at ${atMs}ms failed: $error');
      }

      // ParamStorage delivers its updates in a post-frame callback.
      tester.binding.scheduleFrame();
      await tester.pump();
      await tester.pump();
      stepIndex++;
    }

    if (frameTime > elapsed) {
      await tester.pump(frameTime - elapsed);
      elapsed = frameTime;
    }

    final png = await tester.runAsync(
      () => viewer.captureStoryFrame(
        id,
        pixelRatio: ratio,
        includeBackground: composited,
      ),
    );
    if (png == null) return null;

    File.fromUri(output.resolve('frame-$frame.png')).writeAsBytesSync(png);
  }

  return null;
}

Future<void> _applyStep(
  WidgetTester tester,
  SandboxedCliSession viewer,
  Finder viewport,
  Map<String, dynamic> step,
) async {
  switch (step) {
    case {'tap': final Map target}:
      await tester.tapAt(_targetPoint(tester, viewport, target));
    case {'drag': {'target': final Map target, 'delta': final List delta}}:
      await tester.dragFrom(
        _targetPoint(tester, viewport, target),
        Offset((delta[0] as num).toDouble(), (delta[1] as num).toDouble()),
      );
    case {'params': final Map params}:
      await viewer.execute('params', {'values': params});
    case {'addons': final Map addons}:
      await viewer.execute('addons', {'values': addons, 'reset': <String>[]});
  }
}

Offset _targetPoint(WidgetTester tester, Finder viewport, Map target) {
  if (target['point'] case final List point) {
    final box = tester.renderObject<RenderBox>(viewport);

    return box.localToGlobal(
      Offset(
        box.size.width * (point[0] as num),
        box.size.height * (point[1] as num),
      ),
    );
  }

  final finder = switch (target) {
    {'key': final String key} => find.byKey(ValueKey(key)),
    {'text': final String text} => find.text(text),
    _ => throw ArgumentError.value(target, 'target'),
  };
  final matches = find.descendant(of: viewport, matching: finder).hitTestable();

  if (matches.evaluate().length != 1) {
    throw StateError('Expected exactly one visible story target for $target.');
  }

  return tester.getCenter(matches);
}
''';
