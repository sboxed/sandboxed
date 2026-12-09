import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Theme, ThemeMode;
import 'package:sandboxed/addons/addon.dart';
import 'package:sandboxed/addons/interactive_viewer/interactive_viewer_addon.dart';
import 'package:sandboxed/addons/reload/reload_addon.dart';
import 'package:sandboxed/addons/theme/theme_addon.dart';
import 'package:sandboxed/addons/viewport/viewport_addon.dart';
import 'package:sandboxed/provider/addons.dart';
import 'package:sandboxed/provider/component_tree.dart';
import 'package:sandboxed/provider/params.dart';
import 'package:sandboxed/provider/selected.dart';
import 'package:sandboxed/provider/settings.dart';
import 'package:sandboxed/provider/tags.dart';
import 'package:sandboxed/provider/theme_mode.dart';
import 'package:sandboxed/routing/sandboxed_route.dart';
import 'package:sandboxed/routing/sandboxed_route_parser.dart';
import 'package:sandboxed/routing/sandboxed_router_delegate.dart';
import 'package:sandboxed/routing/state_query.dart';
import 'package:sandboxed/src/capture_png.dart';
import 'package:sandboxed/src/cli/enabled.dart';
import 'package:sandboxed/tree/component_tree_node.dart';
import 'package:sandboxed_core/sandboxed_core.dart';

import 'local_control_stub.dart' if (dart.library.io) 'local_control_io.dart';

export 'enabled.dart';

typedef _StopControl = Future<void> Function();

bool _registered = false;
Future<_StopControl?>? _localControl;
final _sessions = <SandboxedCliSession>[];

SandboxedCliSession? get activeCliSession => _sessions.lastOrNull;

ValueKey<(String, String)> cliViewportKey(String id) =>
    ValueKey(('sandboxed-cli-viewport', id));

class SandboxedCliSession {
  SandboxedCliSession(this._ref, this._router);

  final WidgetRef _ref;
  final SandboxedRouterDelegate _router;
  Future<void> _pending = Future.value();

  void attach() {
    _sessions.add(this);

    if (cliHeadless) return;

    _localControl ??= _startControl();

    if (_registered) return;

    developer.registerExtension('ext.sandboxed.command', (_, request) async {
      try {
        if (_sessions.isEmpty) throw StateError('The viewer is not mounted.');

        final arguments = jsonDecode(request['arguments'] ?? '{}');
        final result = await _sessions.last.execute(
          request['command']!,
          arguments as Map<String, dynamic>,
        );

        return developer.ServiceExtensionResponse.result(
          jsonEncode({'result': result}),
        );
      } catch (error) {
        return developer.ServiceExtensionResponse.error(
          developer.ServiceExtensionResponse.extensionError,
          error.toString(),
        );
      }
    });
    _registered = true;
  }

  Future<_StopControl?> _startControl() async {
    try {
      return await startLocalControl((command, arguments) async {
        final session = activeCliSession;

        if (command == 'ping') return session != null;

        if (session == null) throw StateError('The viewer is not mounted.');

        return session.execute(command, arguments);
      });
    } catch (error, stack) {
      developer.log(
        'Could not start local viewer control',
        error: error,
        stackTrace: stack,
      );

      return null;
    }
  }

  void detach() {
    _sessions.remove(this);

    if (_sessions.isEmpty && _localControl != null) {
      final control = _localControl!;
      _localControl = null;
      unawaited(control.then((stop) async => stop?.call()));
    }
  }

  Iterable<String> renderableStoryIds() sync* {
    final tree = _ref.read(componentTreeNotifierProvider);

    for (final node in _entries(tree)) {
      if (node is StoryNode ||
          (node is ComponentNode &&
              node.component.stories.length == 1 &&
              node.component.meta.documentation.isEmpty)) {
        yield node.id;
      }
    }
  }

  Future<Object?> execute(String command, Map<String, dynamic> arguments) {
    final result = _pending.then((_) {
      if (!_ref.context.mounted) throw StateError('The viewer was closed.');

      return switch (command) {
        'list' || 'search' => _catalog(arguments),
        'show' => _describe(_entry(arguments['id'] as String), details: true),
        'open' => _open(arguments),
        'link' => _link(),
        'params' => _params(arguments),
        'addons' => _addons(arguments),
        'pan' => _pan(arguments),
        'settings' => _settings(arguments),
        'reload' => _reload(arguments['story'] as String?),
        'screenshot' => _screenshot(arguments),
        _ => throw ArgumentError.value(command, 'command', 'Unknown command'),
      };
    });
    _pending = result.then<void>((_) {}, onError: (Object _) {});

    return result;
  }

  SandboxedRoute get _route =>
      _router.currentConfiguration ?? const SandboxedRoute.nothing();

  ElementNode _entry(String id) {
    final node = _ref.read(nodeProvider(id))?.data.data;

    return switch (node) {
      ComponentNode() || StoryNode() || DocumentationNode() => node!,
      _ => throw ArgumentError.value(id, 'id', 'Unknown catalog entry'),
    };
  }

  Iterable<ElementNode> _entries(Tree tree) sync* {
    final node = tree.data.data;

    if (node is ComponentNode ||
        node is StoryNode ||
        node is DocumentationNode) {
      yield node;
    }

    for (final child in tree.children) {
      yield* _entries(child);
    }
  }

  List<Map<String, Object?>> _catalog(Map<String, dynamic> arguments) {
    final tree = _ref.read(componentTreeNotifierProvider);
    final type = arguments['type'];
    final query = (arguments['query'] as String?)?.trim().toLowerCase() ?? '';
    final tags = (arguments['tags'] as List? ?? const []).cast<String>();

    final matches = <Map<String, Object?>>[];

    for (final node in _entries(tree)) {
      final entry = _describe(node);
      final entryTags = entry['tags'] as List<String>;

      if (type != null && type != entry['type']) continue;
      if (!entryTags.toSet().containsAll(tags)) continue;

      final fields = [node.id, node.title, ...entryTags];

      if (fields.any((field) => field.toLowerCase().contains(query))) {
        matches.add(entry);
      }
    }

    return matches;
  }

  Map<String, Object?> _describe(ElementNode node, {bool details = false}) {
    final (type, component) = switch (node) {
      ComponentNode(:final component) => ('component', component),
      StoryNode(:final component) => ('story', component),
      DocumentationNode(:final component) => ('document', component),
      _ => throw ArgumentError.value(node, 'node', 'Expected a catalog entry'),
    };
    final story = node is StoryNode ? node.story : null;
    final tags = _ref.read(tagsResolverProvider).resolveTags(component, story);

    return {
      'id': node.id,
      'title': node.title,
      'type': type,
      'tags': tags.toList()..sort(),
      if (details) ...{
        'component': component.meta.name,
        'module': component.module,
        if (node is DocumentationNode) 'content': node.document.content,
        if (node is ComponentNode)
          'entries': [
            for (final child in _ref.read(nodeProvider(node.id))!.children)
              ..._entries(child).map((child) => child.id),
          ],
      },
    };
  }

  Future<String> _open(Map<String, dynamic> arguments) async {
    final target = arguments['id'] as String;
    final uri = Uri.tryParse(target);
    final link =
        uri != null &&
            (target.startsWith('/') || uri.host.isNotEmpty) &&
            const {
              '/story',
              '/document',
              '/settings',
              '/nothing',
            }.contains(uri.path)
        ? uri
        : null;
    final id = link?.queryParameters['path'] ?? (link?.path ?? target);
    final path = switch (id) {
      '/settings' || '/nothing' => id,
      _ => switch (_entry(id)) {
        DocumentationNode() => '/document',
        ComponentNode(:final component) when component.stories.isEmpty =>
          throw StateError('Select a document ID from this component.'),
        _ => '/story',
      },
    };
    final params =
        arguments['params'] as String? ?? link?.queryParameters['params'];
    final global =
        arguments['global'] as String? ?? link?.queryParameters['global'];

    if ((params != null && path != '/story') ||
        (global != null && path == '/settings')) {
      throw ArgumentError('The supplied state does not apply to $path.');
    }

    if (params != null) decodeStateQuery(params);
    if (global != null) decodeStateQuery(global);

    final query = <String, String>{
      if (path == '/story' || path == '/document') 'path': id,
      if (params != null && params.isNotEmpty) 'params': params,
      if (global != null && global.isNotEmpty) 'global': global,
    };
    final route = await const SandboxedRouteInformationParser()
        .parseRouteInformation(
          RouteInformation(
            uri: Uri(path: path, queryParameters: query.isEmpty ? null : query),
          ),
        );

    if (path == '/nothing') {
      _ref.read(selectedElementNotifierProvider.notifier).clear();
    }

    await _router.setNewRoutePath(route);

    return _route.url;
  }

  String _link() {
    final route = _route;

    if (route case SandboxedRoute(type: RouteType.story, id: final id?)) {
      _ref.read(paramsQueryProvider(id).notifier).refresh();
    }

    return _route.url;
  }

  Future<String> _storyId(String? story) async {
    if (story != null) {
      final node = _entry(story);

      if (node is! StoryNode &&
          !(node is ComponentNode && node.component.stories.isNotEmpty)) {
        throw ArgumentError.value(story, 'story', 'Expected a story ID');
      }

      await _open({'id': story});
      await _nextFrame();
    }

    final selection = _ref.read(selectedElementProvider);
    final id = _ref.read(selectedElementNotifierProvider);

    if (selection is! StorySelection || id == null) {
      throw StateError('Select a story first.');
    }

    return id;
  }

  Future<Map<String, Object?>> _params(Map<String, dynamic> arguments) async {
    final id = await _storyId(arguments['story'] as String?);
    final storage = _ref.read(paramsProvider(id));
    final entries = storage.items;
    final values = arguments['values'] as Map<String, dynamic>;
    final updates = <String, dynamic>{};

    for (final entry in values.entries) {
      final param = entries[entry.key];
      final serializer = param?.serializer;

      if (param == null || serializer == null) {
        throw ArgumentError.value(
          entry.key,
          'parameter',
          'Unknown or read-only',
        );
      }

      final value = serializer.$deserialize(entry.value);

      if ((value == null && entry.value != null) ||
          !param.acceptsValue(value)) {
        throw ArgumentError.value(
          entry.value,
          entry.key,
          'Invalid parameter value',
        );
      }

      updates[entry.key] = value;
    }

    if (arguments['reset'] == true) {
      storage.reset();
    }

    for (final entry in updates.entries) {
      storage.update(entry.key, entry.value);
    }

    if (arguments['reset'] == true || updates.isNotEmpty) {
      _ref.read(paramsQueryProvider(id).notifier).refresh();
    }

    return {
      'story': id,
      'params': {
        for (final entry in storage.items.entries)
          entry.key: {
            'value': _paramValue(entry.value, entry.value.value),
            'initial': _paramValue(entry.value, entry.value.initial),
            'required': entry.value.required,
            'serializable': entry.value.serializer != null,
            'changed': entry.value.changed,
          },
      },
    };
  }

  Object? _paramValue(ParamValue<dynamic> param, Object? value) {
    if (value == null) return null;

    final serializer = param.serializer;

    if (serializer is PrimitiveParamSerializer) return value;

    return serializer?.$serialize(value) ?? value.toString();
  }

  List<Map<String, Object?>> _addons(Map<String, dynamic> arguments) {
    final addons = _ref.read(addonsProvider);
    final values = arguments['values'] as Map<String, dynamic>;
    final resets = (arguments['reset'] as List).cast<String>();
    final byId = {for (final addon in addons) addon.id: addon};
    final changes = <Addon, dynamic>{};
    final previous = <Addon, dynamic>{};

    for (final id in {...resets, ...values.keys}) {
      final addon = byId[id];
      final state = addon?.encode();

      if (addon == null || state == null) {
        throw ArgumentError.value(id, 'addon', 'Unknown or read-only');
      }

      previous[addon] = state;
      changes[addon] = values.containsKey(id)
          ? values[id]
          : addon.initialSerializedState;
    }

    final applied = <Addon>[];

    try {
      for (final entry in changes.entries) {
        applied.add(entry.key);
        entry.key.decode(entry.value);
      }
    } catch (error) {
      for (final addon in applied.reversed) {
        addon.decode(previous[addon]);
      }

      rethrow;
    }

    return [
      for (final addon in addons)
        {
          'id': addon.id,
          'state': addon.encode(),
          'initial': addon.initialSerializedState,
          if (addon is ThemeAddon) 'choices': addon.themes.keys.toList(),
          if (addon is ViewportAddon) 'devices': addon.deviceIds,
        },
    ];
  }

  Future<Map<String, Object?>> _pan(Map<String, dynamic> arguments) async {
    await _storyId(arguments['story'] as String?);

    final addon = _ref
        .read(addonsProvider)
        .whereType<InteractiveViewerAddon>()
        .firstOrNull;

    if (addon == null) {
      throw StateError('The viewer has no pan and zoom addon.');
    }

    final reset = arguments['reset'] == true;
    final x = (arguments['x'] as num?)?.toDouble();
    final y = (arguments['y'] as num?)?.toDouble();
    final zoom = (arguments['zoom'] as num?)?.toDouble();

    if (reset) {
      addon.resetTransform();
    } else if (x != null || y != null || zoom != null) {
      addon.setTransform(x: x, y: y, zoom: zoom);
    }

    return {
      'enabled': addon.value,
      'x': addon.panX,
      'y': addon.panY,
      'zoom': addon.zoom,
    };
  }

  Map<String, Object?> _settings(Map<String, dynamic> arguments) {
    final current = _ref.read(settingStorageProvider);
    final values = Map<String, dynamic>.of(
      arguments['values'] as Map<String, dynamic>,
    );
    final currentTheme = _ref.read(themeModeNotifierProvider);
    final theme = values.containsKey('themeMode')
        ? ThemeMode.values.byName(values.remove('themeMode') as String)
        : currentTheme;
    final json = current.toJson();

    for (final key in values.keys) {
      if (!json.containsKey(key)) {
        throw ArgumentError.value(key, 'setting', 'Unknown setting');
      }
    }

    final next = Settings.fromJson({...json, ...values});
    final scale = next.interfaceScale;

    if (scale != null && (!scale.isFinite || scale < 0.2 || scale > 4)) {
      throw ArgumentError.value(scale, 'interfaceScale', 'Expected 0.2 to 4');
    }

    if (next != current) {
      _ref.read(settingStorageProvider.notifier).update((_) => next);
    }

    if (theme != currentTheme) {
      _ref.read(themeModeNotifierProvider.notifier).setMode(theme);
    }

    return {...next.toJson(), 'themeMode': theme.name};
  }

  Future<String> _reload(String? story) async {
    final id = await _storyId(story);
    final addon = _ref.read(addonsProvider).whereType<ReloadAddon>().first;
    addon.value++;

    return id;
  }

  Future<String> _screenshot(Map<String, dynamic> arguments) async {
    final id = await _storyId(arguments['story'] as String?);
    final pixelRatio = (arguments['pixelRatio'] as num?)?.toDouble();
    await _nextFrame();
    final png = await captureStoryFrame(id, pixelRatio: pixelRatio);

    return base64Encode(png);
  }

  Future<Uint8List> captureStoryFrame(
    String id, {
    double? pixelRatio,
    bool trimTransparent = false,
    bool includeBackground = false,
  }) async {
    final root = _router.navigatorKey.currentContext;
    final key = cliViewportKey(id);
    BuildContext? viewport;

    void visit(Element element) {
      if (element.widget.key == key) viewport = element;

      element.visitChildren(visit);
    }

    root?.visitChildElements(visit);

    final context = viewport;
    final boundary = context?.findRenderObject();

    if (context == null ||
        !context.mounted ||
        boundary is! RenderRepaintBoundary ||
        !boundary.hasSize) {
      throw StateError('The selected story viewport is not rendered.');
    }

    final ratio = pixelRatio ?? MediaQuery.devicePixelRatioOf(context);

    return capturePng(
      boundary,
      ratio,
      trimTransparent: trimTransparent,
      background: includeBackground
          ? Theme.of(context).scaffoldBackgroundColor
          : null,
    );
  }

  Future<void> _nextFrame() =>
      WidgetsBinding.instance.endOfFrame.timeout(const Duration(seconds: 5));
}
