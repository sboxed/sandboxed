import 'dart:convert';

import 'package:flat/flat.dart';
import 'package:sandboxed/widgets/revive.dart';

Map<String, dynamic> decodeStateQuery(String query) {
  if (query.startsWith('{')) {
    return jsonDecode(query) as Map<String, dynamic>;
  }

  final entries = <String, dynamic>{};

  for (final pair in query.split(';')) {
    final separator = pair.indexOf(':');

    if (separator <= 0) continue;

    final value = pair.substring(separator + 1);
    entries[pair.substring(0, separator)] = _decodeLegacyValue(value);
  }

  return unflatten(entries);
}

Object? _decodeLegacyValue(String value) {
  try {
    return jsonDecode(value);
  } on FormatException {
    return revive(value);
  }
}
