import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_cors_headers/shelf_cors_headers.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

import 'package:pos_ranga_cust_screen/config.dart';
import 'package:pos_ranga_cust_screen/services/logging_service.dart';
import 'package:pos_ranga_cust_screen/window/window_manager.dart';

/// Singleton that manages the local HTTP API server.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  HttpServer? _server;
  final LoggingService _log = LoggingService.instance;

  // ── Helpers ──────────────────────────────────────────────────────────────

  static const _jsonHeaders = {'Content-Type': 'application/json'};

  Response _jsonOk(Map<String, dynamic> body) =>
      Response.ok(jsonEncode(body), headers: _jsonHeaders);

  Response _jsonError(int statusCode, String message) =>
      Response(statusCode,
          body: jsonEncode({'error': message}), headers: _jsonHeaders);

  // ── Routes ───────────────────────────────────────────────────────────────

  Router _buildRouter() {
    final router = Router();

    // GET /ping
    router.get('/ping', (Request request) async {
      _log.logInfo('GET /ping');
      return _jsonOk({
        'status': 'running',
        'version': AppConfig.appVersion,
      });
    });

    // POST /customer/open
    router.post('/customer/open', (Request request) async {
      try {
        final body = await request.readAsString();
        if (body.isEmpty) {
          return _jsonError(400, 'Request body is empty');
        }
        final payload = jsonDecode(body) as Map<String, dynamic>;
        final url = payload['url'] as String?;
        if (url == null || url.isEmpty) {
          return _jsonError(400, 'Missing or empty "url" field');
        }
        // Read token from payload or Authorization header
        String? token = payload['token'] as String?;
        if (token == null || token.isEmpty) {
          final authHeader = request.headers['Authorization'] ?? request.headers['authorization'];
          if (authHeader != null && authHeader.startsWith('Bearer ')) {
            token = authHeader.substring(7);
          }
        }
        _log.logInfo('POST /customer/open – url=$url (has token: ${token != null && token.isNotEmpty})');
        await CustomerWindowManager.instance.open(url, token: token);
        return Response(201,
            body: jsonEncode({'message': 'Customer window opened'}),
            headers: _jsonHeaders);
      } on StateError catch (e) {
        // No second monitor
        _log.logWarning('POST /customer/open – $e');
        return _jsonError(409, e.message);
      } on FormatException catch (e) {
        return _jsonError(400, 'Invalid JSON: ${e.message}');
      } catch (e, st) {
        _log.logError('POST /customer/open – unexpected error', e, st);
        return _jsonError(500, 'Unexpected failure');
      }
    });

    // POST /customer/close
    router.post('/customer/close', (Request request) async {
      try {
        _log.logInfo('POST /customer/close');
        await CustomerWindowManager.instance.close();
        return _jsonOk({'message': 'Customer window closed'});
      } catch (e, st) {
        _log.logError('POST /customer/close – error', e, st);
        return _jsonError(500, 'Unexpected failure');
      }
    });

    // POST /customer/reload
    router.post('/customer/reload', (Request request) async {
      try {
        _log.logInfo('POST /customer/reload');
        await CustomerWindowManager.instance.reload();
        return _jsonOk({'message': 'WebView reloaded'});
      } catch (e, st) {
        _log.logError('POST /customer/reload – error', e, st);
        return _jsonError(500, 'Unexpected failure');
      }
    });

    // POST /customer/changeUrl
    router.post('/customer/changeUrl', (Request request) async {
      try {
        final body = await request.readAsString();
        if (body.isEmpty) {
          return _jsonError(400, 'Request body is empty');
        }
        final payload = jsonDecode(body) as Map<String, dynamic>;
        final url = payload['url'] as String?;
        if (url == null || url.isEmpty) {
          return _jsonError(400, 'Missing or empty "url" field');
        }
        // Read token from payload or Authorization header
        String? token = payload['token'] as String?;
        if (token == null || token.isEmpty) {
          final authHeader = request.headers['Authorization'] ?? request.headers['authorization'];
          if (authHeader != null && authHeader.startsWith('Bearer ')) {
            token = authHeader.substring(7);
          }
        }
        _log.logInfo('POST /customer/changeUrl – url=$url (has token: ${token != null && token.isNotEmpty})');
        await CustomerWindowManager.instance.changeUrl(url, token: token);
        return _jsonOk({'message': 'URL changed'});
      } on FormatException catch (e) {
        return _jsonError(400, 'Invalid JSON: ${e.message}');
      } catch (e, st) {
        _log.logError('POST /customer/changeUrl – error', e, st);
        return _jsonError(500, 'Unexpected failure');
      }
    });

    // GET /customer/status
    router.get('/customer/status', (Request request) async {
      try {
        _log.logInfo('GET /customer/status');
        final status = CustomerWindowManager.instance.status();
        return _jsonOk(status);
      } catch (e, st) {
        _log.logError('GET /customer/status – error', e, st);
        return _jsonError(500, 'Unexpected failure');
      }
    });

    // Catch-all for unknown routes
    router.all('/<ignored|.*>', (Request request) {
      return _jsonError(404, 'Unknown endpoint: ${request.url}');
    });

    return router;
  }

  // ── Server lifecycle ─────────────────────────────────────────────────────

  /// Starts the HTTP server (non-blocking). If already running, does nothing.
  Future<void> start() async {
    if (_server != null) return;

    final router = _buildRouter();
    final handler = const Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(corsHeaders())
        .addHandler(router.call);

    _server = await shelf_io.serve(
      handler,
      InternetAddress.loopbackIPv4,
      AppConfig.serverPort,
    );

    _log.logInfo(
      'API server listening on http://${_server!.address.host}:${_server!.port}',
    );
  }

  /// Stops the HTTP server.
  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
    _log.logInfo('API server stopped');
  }

  /// Whether the server is currently running.
  bool get isRunning => _server != null;
}
