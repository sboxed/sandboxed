import 'dart:convert';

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
