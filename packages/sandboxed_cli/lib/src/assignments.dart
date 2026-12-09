import 'dart:convert';

import 'package:args/args.dart';

void addStateOptions(ArgParser parser) {
  parser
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
    );
}

Map<String, Map<String, Object?>> parseStateOptions(
  ArgResults options,
  Never Function(String) usageException,
) => {
  for (final name in ['param', 'addon', 'setting'])
    name: parseAssignments(options.multiOption(name), usageException),
};

Map<String, Object?> parseAssignments(
  Iterable<String> assignments,
  Never Function(String) usageException,
) {
  final values = <String, Object?>{};

  for (final assignment in assignments) {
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
