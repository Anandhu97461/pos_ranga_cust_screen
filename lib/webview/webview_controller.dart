import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_windows/webview_windows.dart';
import 'package:pos_ranga_cust_screen/services/logging_service.dart';

/// Singleton wrapper around the WebView2 [WebviewController].
///
/// Call [init] once at startup. After that, use [loadUrl], [reload],
/// and embed [widget] in the Flutter widget tree.
class WebViewControllerWrapper {
  WebViewControllerWrapper._();
  static final WebViewControllerWrapper instance = WebViewControllerWrapper._();

  final WebviewController _controller = WebviewController();
  final LoggingService _log = LoggingService.instance;
  final List<StreamSubscription> _subscriptions = [];
  bool _initialised = false;
  String? _currentUrl;

  /// Whether the controller has been initialised.
  bool get isInitialised => _initialised;

  /// The current URL loaded in the WebView, if any.
  String? get currentUrl => _currentUrl;

  /// Initialise the WebView2 controller. Must be called once before use.
  Future<void> init() async {
    if (_initialised) return;

    try {
      await _controller.initialize();

      // Log URL changes
      _subscriptions.add(_controller.url.listen((url) {
        _log.logInfo('WebView navigated to: $url');
      }));

      // Log loading state changes
      _subscriptions.add(_controller.loadingState.listen((state) {
        if (state == LoadingState.navigationCompleted) {
          _log.logInfo('WebView navigation completed');
        }
      }));

      // Deny pop-up windows
      await _controller.setPopupWindowPolicy(WebviewPopupWindowPolicy.deny);
      await _controller.setBackgroundColor(Colors.black);

      _initialised = true;
      _log.logInfo('WebView controller initialised (WebView2)');
    } on PlatformException catch (e) {
      _log.logError('Failed to initialise WebView2: ${e.code} – ${e.message}');
      rethrow;
    }
  }

  /// Loads the given [url] in the WebView.
  Future<void> loadUrl(String url) async {
    _ensureInit();
    await _controller.loadUrl(url);
    _currentUrl = url;
    _log.logInfo('WebView loading URL: $url');
  }

  /// Reloads the current page.
  Future<void> reload() async {
    _ensureInit();
    await _controller.reload();
    _log.logInfo('WebView reloaded');
  }

  /// Suspends the WebView rendering (saves resources when hidden).
  Future<void> suspend() async {
    _ensureInit();
    await _controller.suspend();
    _log.logInfo('WebView suspended');
  }

  /// Resumes the WebView rendering.
  Future<void> resume() async {
    _ensureInit();
    await _controller.resume();
    _log.logInfo('WebView resumed');
  }

  /// Returns the [Widget] to embed in the Flutter widget tree.
  Widget get widget {
    _ensureInit();
    return Webview(_controller);
  }

  /// Disposes the controller and cancels all subscriptions.
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _controller.dispose();
    _initialised = false;
    _log.logInfo('WebView controller disposed');
  }

  void _ensureInit() {
    if (!_initialised) {
      throw StateError('WebViewControllerWrapper.init() has not been called');
    }
  }
}
