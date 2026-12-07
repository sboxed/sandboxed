import 'dart:async';
import 'dart:convert';

import 'package:vm_service/utils.dart';
import 'package:vm_service/vm_service.dart';
import 'package:vm_service/vm_service_io.dart';

const _extension = 'ext.sandboxed.command';

Future<Object?> callViewer(
  String address,
  String command,
  Map<String, Object?> arguments,
) async {
  final uri = Uri.tryParse(address);

  if (uri == null ||
      !const {'http', 'https', 'ws', 'wss'}.contains(uri.scheme) ||
      uri.host.isEmpty) {
    throw const FormatException(
      'Expected an HTTP or WebSocket VM service URL.',
    );
  }

  final socket = convertToWebSocketUrl(serviceProtocolUrl: uri);
  final service = await vmServiceConnectUri(socket.toString());

  try {
    return await _call(
      service,
      command,
      arguments,
    ).timeout(const Duration(seconds: 30));
  } finally {
    await service.dispose();
  }
}

Future<Object?> _call(
  VmService service,
  String command,
  Map<String, Object?> arguments,
) async {
  final vm = await service.getVM();

  for (final reference in vm.isolates ?? const <IsolateRef>[]) {
    final isolate = await service.getIsolate(reference.id!);

    if (isolate.extensionRPCs?.contains(_extension) != true) continue;

    final response = await service.callServiceExtension(
      _extension,
      isolateId: isolate.id,
      args: {'command': command, 'arguments': jsonEncode(arguments)},
    );

    return response.json?['result'];
  }

  throw StateError(
    'No Sandboxed viewer is ready. Start the app with `sandboxed run` '
    'and use the Dart VM service URL printed by Flutter.',
  );
}
