import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'package:pos_ranga_cust_screen/app.dart';
import 'package:pos_ranga_cust_screen/services/logging_service.dart';
import 'package:pos_ranga_cust_screen/services/startup_service.dart';
import 'package:pos_ranga_cust_screen/services/health_service.dart';
import 'package:pos_ranga_cust_screen/services/system_tray_service.dart';
import 'package:pos_ranga_cust_screen/api/api_service.dart';
import 'package:pos_ranga_cust_screen/webview/webview_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── 1. Initialise window_manager (must happen before runApp) ──
  await windowManager.ensureInitialized();

  // Hide the window immediately so the app starts silently.
  const windowOptions = WindowOptions(
    size: Size(800, 600),
    center: false,
    skipTaskbar: true,
    titleBarStyle: TitleBarStyle.hidden,
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.hide(); // Start hidden
  });

  // ── 2. Initialise logging ──
  await LoggingService.instance.init();
  LoggingService.instance.logInfo('Application started');

  // ── 3. Register for Windows auto-start ──
  await StartupService.instance.enableAutoStart();

  // ── 4. Initialise WebView controller ──
  await WebViewControllerWrapper.instance.init();

  // ── 5. Initialise System Tray ──
  await SystemTrayService.instance.init();

  // ── 6. Start local HTTP API server (non-blocking) ──
  await ApiService.instance.start();

  // ── 7. Start periodic health checks ──
  HealthService.instance.start();

  // ── 8. Run the root widget (renders WebView when window is shown) ──
  runApp(const App());
}
