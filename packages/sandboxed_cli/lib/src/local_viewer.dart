import 'dart:async';
import 'dart:convert';
import 'dart:io';

const viewerEndpointEnv = 'SANDBOXED_CLI_ENDPOINT_FILE';

File viewerEndpoint(Directory project) =>
    File.fromUri(project.uri.resolve('.dart_tool/sandboxed-viewer.json'));

class LocalViewer {
  LocalViewer._(this._port, this._token);

  final int _port;
  final String _token;

  static Future<LocalViewer?> discover(Directory project) async {
    try {
      final file = viewerEndpoint(project);
      final data = jsonDecode(await file.readAsString());

      if (data case {'port': final int port, 'token': final String token}
          when port > 0 && port <= 65535 && token.isNotEmpty) {
        final viewer = LocalViewer._(port, token);
        final ready = await viewer._call(
          'ping',
          {},
          const Duration(milliseconds: 500),
        );

        if (ready == true) return viewer;
      }
    } on IOException {
      return null;
    } on FormatException {
      return null;
    } on TimeoutException {
      return null;
    } on StateError {
      return null;
    }

    return null;
  }

  Future<Object?> call(String command, Map<String, Object?> arguments) {
    return _call(command, arguments, const Duration(seconds: 30));
  }

  Future<Object?> _call(
    String command,
    Map<String, Object?> arguments,
    Duration timeout,
  ) async {
    final client = HttpClient()..findProxy = (_) => 'DIRECT';

    try {
      return await (() async {
        final request = await client.post(
          InternetAddress.loopbackIPv4.address,
          _port,
          '/command',
        );
        request.headers
          ..contentType = ContentType.json
          ..set(HttpHeaders.authorizationHeader, 'Bearer $_token');
        request.write(jsonEncode({'command': command, 'arguments': arguments}));
        final response = await request.close();

        if (response.statusCode != HttpStatus.ok) {
          throw HttpException('Viewer returned HTTP ${response.statusCode}.');
        }

        final data = jsonDecode(await utf8.decoder.bind(response).join());

        return switch (data) {
          {'result': final result} => result,
          {'error': final String message} => throw StateError(message),
          _ => throw const FormatException('Invalid viewer response.'),
        };
      })().timeout(timeout);
    } finally {
      client.close(force: true);
    }
  }
}
