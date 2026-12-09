import 'dart:io';

import 'package:sandboxed_cli/src/headless_viewer.dart';
import 'package:test/test.dart';

void main() {
  test('headless viewer lists stories after async startup file I/O', () async {
    final project = Directory.fromUri(
      Directory.current.uri.resolve('../sandboxed/'),
    );
    final target = File.fromUri(
      project.uri.resolve('test/cli/fixtures/async_startup.dart'),
    );

    final stories = await withHeadlessViewer(
      project,
      target,
      {'list': true},
      (result, _) => result,
    );

    expect(stories, ['sandboxed']);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
