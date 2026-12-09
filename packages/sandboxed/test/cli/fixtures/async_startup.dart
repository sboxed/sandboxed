import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:sandboxed/sandboxed.dart';

Future<void> main() async {
  final pubspec = await File('pubspec.yaml').readAsString();
  final projectName = pubspec.split('\n').first.split(': ').last;

  runApp(
    Sandboxed(
      components: [
        Component(
          meta: Meta<Text>(name: projectName),
          stories: [
            Story(
              name: 'Default',
              builder: (context, params) => Text(projectName),
            ),
          ],
        ),
      ],
    ),
  );
}
