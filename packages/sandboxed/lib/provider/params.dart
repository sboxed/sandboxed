import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sandboxed/addons/mixins/param_editor_addon.dart';
import 'package:sandboxed/provider/addons.dart';
import 'package:sandboxed/provider/selected.dart';
import 'package:sandboxed/routing/state_query.dart';
import 'package:sandboxed/utility/debouncer.dart';
import 'package:sandboxed_core/sandboxed_core.dart';

String paramsScopeId(Ref ref) {
  return ref.watch(selectedElementNotifierProvider) ?? '';
}

ParamStorage params(Ref ref, String id) {
  final addons = ref.watch(addonsProvider);

  final editors3 = addons
      .whereType<ParamEditorAddon>()
      .expand((addon) => addon.editors3)
      .toList();

  return ParamStorage(editors3: editors3);
}

final paramsScopeIdProvider = Provider.autoDispose<String>(
  paramsScopeId,
  dependencies: [selectedElementNotifierProvider],
);

final paramsProvider = Provider.autoDispose.family<ParamStorage, String>(
  params,
  dependencies: [addonsProvider],
);

final paramsQueryProvider =
    NotifierProvider.family<ParamsQuery, String?, String>(
      ParamsQuery.new,
      dependencies: [paramsProvider],
    );

class ParamsQuery extends Notifier<String?> {
  ParamsQuery(this.id);

  final String id;
  late ParamStorage _params;
  final _pending = <String, dynamic>{};
  final _debouncer = Debouncer(duration: const Duration(milliseconds: 500));

  String _compute() {
    final state = <String, dynamic>{};

    for (final entry in _params.items.entries) {
      final param = entry.value;
      final serializer = param.serializer;

      if (serializer == null || !param.changed) continue;

      try {
        final value = param.value;
        final data = value == null
            ? null
            : serializer is PrimitiveParamSerializer
            ? value
            : serializer.$serialize(value);

        if (value != null && data == null) continue;

        jsonEncode(data);
        state[entry.key] = data;
      } catch (error) {
        if (kDebugMode) {
          log('Cannot serialize parameter ${entry.key}', error: error);
        }
      }
    }

    return state.isEmpty ? '' : jsonEncode(state);
  }

  void refresh() {
    state = _compute();
    ref.notifyListeners();
  }

  void _update() {
    _debouncer.debounce(() {
      if (!ref.mounted) return;

      refresh();
    });
  }

  @override
  String? build() {
    _params = ref.watch(paramsProvider(id));
    _params.addListener(_update);

    final subscription = _params.onParamRegistered.listen((entry) {
      final (id, param) = entry;

      if (_pending.containsKey(id)) {
        _apply(id, param, _pending.remove(id));
      }
    });

    ref.onDispose(() {
      _debouncer.cancel();
      _params.removeListener(_update);
      subscription.cancel();
    });

    return _compute();
  }

  void applyDeeplink(String query) {
    final values = decodeStateQuery(query);
    _pending.clear();
    final items = _params.items;

    for (final entry in values.entries) {
      if (items[entry.key] case final param?) {
        _apply(entry.key, param, entry.value);
      } else {
        _pending[entry.key] = entry.value;
      }
    }

    state = query;
    ref.notifyListeners();
  }

  void _apply(String id, ParamValue<dynamic> param, Object? encoded) {
    final serializer = param.serializer;

    if (serializer == null) return;

    try {
      final value = encoded == null ? null : serializer.$deserialize(encoded);

      if (encoded == null || value != null) {
        _params.update(id, value);
      }
    } catch (error) {
      if (kDebugMode) log('Cannot apply parameter $id', error: error);
    }
  }
}
