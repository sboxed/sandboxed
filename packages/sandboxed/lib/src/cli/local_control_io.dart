import 'dart:convert';
import 'dart:io';
import 'dart:math';

Future<Future<void> Function()?> startLocalControl(
  Future<Object?> Function(String, Map<String, dynamic>) execute,
) async {
  final path = Platform.environment['SANDBOXED_CLI_ENDPOINT_FILE'];

  if (path == null) return null;

  final endpoint = File(path);
  final random = Random.secure();
  final token = base64UrlEncode(List.generate(32, (_) => random.nextInt(256)));
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  final pendingEndpoint = File('$path.$pid.${server.port}.tmp');

  server.listen((request) async {
    final response = request.response;

    try {
      if (request.method != 'POST' ||
          request.uri.path != '/command' ||
          request.headers.value(HttpHeaders.authorizationHeader) !=
              'Bearer $token') {
        response.statusCode = HttpStatus.notFound;
        return;
      }

      response.headers.contentType = ContentType.json;
      final data = jsonDecode(await utf8.decoder.bind(request).join()) as Map;
      final result = await execute(
        data['command'] as String,
        data['arguments'] as Map<String, dynamic>,
      );
      response.write(jsonEncode({'result': result}));
    } catch (error) {
      response.write(jsonEncode({'error': error.toString()}));
    } finally {
      await response.close();
    }
  });

  try {
    await endpoint.parent.create(recursive: true);
    await pendingEndpoint.create(exclusive: true);

    if (!Platform.isWindows) {
      final permissions = await Process.run(
        'chmod',
        ['600', pendingEndpoint.path],
      );

      if (permissions.exitCode != 0) {
        throw FileSystemException('Could not protect viewer endpoint', path);
      }
    }

    await pendingEndpoint.writeAsString(
      jsonEncode({
        'port': server.port,
        'token': token,
      }),
    );
    await pendingEndpoint.rename(path);
  } catch (_) {
    await server.close(force: true);

    if (await pendingEndpoint.exists()) await pendingEndpoint.delete();

    rethrow;
  }

  return () async {
    await server.close(force: true);
  };
}
