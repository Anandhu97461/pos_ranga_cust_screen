import 'package:window_manager/window_manager.dart';
import 'package:pos_ranga_cust_screen/monitor/monitor_service.dart';
import 'package:pos_ranga_cust_screen/webview/webview_controller.dart';
import 'package:pos_ranga_cust_screen/services/logging_service.dart';

/// Singleton managing the lifecycle of the single customer display window.
///
/// The Flutter application uses a single window. When IDLE the window is hidden.
/// When the merchant website calls /customer/open, the window is moved to the
/// secondary monitor, set to borderless fullscreen, and shown with the WebView
/// loading the customer URL.
class CustomerWindowManager {
  CustomerWindowManager._();
  static final CustomerWindowManager instance = CustomerWindowManager._();

  final LoggingService _log = LoggingService.instance;
  final MonitorService _monitorService = MonitorService.instance;

  bool _opened = false;
  String? _currentUrl;
  int _monitorIndex = -1;

  /// Whether the customer display window is currently visible.
  bool get isOpen => _opened;

  /// Opens (or re-focuses) the customer window on the secondary monitor.
  ///
  /// If the window is already open and the URL matches, it is simply focused.
  /// If the URL differs, the WebView navigates to the new URL.
  /// Throws [StateError] when no second monitor is available.
  Future<void> open(String url, {String? token}) async {
    if (_opened) {
      _log.logInfo('Customer window already open – bringing to front');
      await windowManager.focus();
      if (url != _currentUrl) {
        await WebViewControllerWrapper.instance.loadUrl(url, token: token);
        _currentUrl = url;
      }
      return;
    }

    // Detect secondary monitor (throws if not available)
    final monitor = await _monitorService.getSecondaryMonitor();

    // Position and configure the window
    await windowManager.setPosition(monitor.position);
    await windowManager.setSize(monitor.size);
    await windowManager.setResizable(false);
    await windowManager.setMinimizable(false);
    await windowManager.setMaximizable(false);
    await windowManager.setClosable(false);
    await windowManager.setSkipTaskbar(true);
    await windowManager.setAlwaysOnTop(true);
    await windowManager.setTitleBarStyle(TitleBarStyle.hidden);
    await windowManager.setFullScreen(true);

    // Load URL in the WebView
    await WebViewControllerWrapper.instance.loadUrl(url, token: token);

    // Show the window
    await windowManager.show();
    await windowManager.focus();

    _opened = true;
    _currentUrl = url;
    _monitorIndex = monitor.index;

    _log.logInfo(
      'Customer window opened on monitor ${monitor.index} '
      '(${monitor.size.width.toInt()}x${monitor.size.height.toInt()}) '
      'with URL: $url',
    );
  }

  /// Closes (hides) the customer window. The agent keeps running silently.
  Future<void> close() async {
    if (!_opened) return;
    await windowManager.setFullScreen(false);
    await windowManager.hide();
    _opened = false;
    _currentUrl = null;
    _monitorIndex = -1;
    _log.logInfo('Customer window closed');
  }

  /// Reloads the WebView content.
  Future<void> reload() async {
    if (!_opened) return;
    await WebViewControllerWrapper.instance.reload();
    _log.logInfo('Customer WebView reloaded');
  }

  /// Changes the WebView URL without recreating the window.
  Future<void> changeUrl(String url, {String? token}) async {
    if (!_opened) {
      _log.logWarning('changeUrl called but window is not open');
      return;
    }
    await WebViewControllerWrapper.instance.loadUrl(url, token: token);
    _currentUrl = url;
    _log.logInfo('Customer WebView URL changed to $url');
  }

  /// Moves the customer window to the given [monitor].
  Future<void> moveToMonitor(MonitorInfo monitor) async {
    if (!_opened) return;
    await windowManager.setPosition(monitor.position);
    await windowManager.setSize(monitor.size);
    _monitorIndex = monitor.index;
    _log.logInfo('Customer window moved to monitor ${monitor.index}');
  }

  /// Returns a JSON-serialisable status map.
  Map<String, dynamic> status() => {
        'opened': _opened,
        'monitor': _monitorIndex,
        'fullscreen': _opened,
        'url': _currentUrl,
      };
}
