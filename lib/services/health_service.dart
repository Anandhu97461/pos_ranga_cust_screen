import 'dart:async';
import 'package:pos_ranga_cust_screen/config.dart';
import 'package:pos_ranga_cust_screen/services/logging_service.dart';
import 'package:pos_ranga_cust_screen/api/api_service.dart';
import 'package:pos_ranga_cust_screen/monitor/monitor_service.dart';
import 'package:pos_ranga_cust_screen/window/window_manager.dart';

/// Periodic health-check service that verifies the API server,
/// window, and monitor state and attempts auto-recovery.
class HealthService {
  HealthService._();
  static final HealthService instance = HealthService._();

  Timer? _timer;
  final LoggingService _log = LoggingService.instance;

  /// Start the periodic health check.
  void start() {
    if (_timer != null) return;
    _timer = Timer.periodic(
      Duration(seconds: AppConfig.healthCheckIntervalSeconds),
      (_) => _runCheck(),
    );
    _log.logInfo(
      'Health service started (interval: ${AppConfig.healthCheckIntervalSeconds}s)',
    );
  }

  /// Stop the periodic health check.
  void stop() {
    _timer?.cancel();
    _timer = null;
    _log.logInfo('Health service stopped');
  }

  Future<void> _runCheck() async {
    try {
      // 1. Check that the HTTP server is still alive
      if (!ApiService.instance.isRunning) {
        _log.logWarning('Health: API server not running – restarting');
        await ApiService.instance.start();
      }

      // 2. If the customer window is open, verify the monitor is still available
      if (CustomerWindowManager.instance.isOpen) {
        try {
          final monitors = await MonitorService.instance.getAllMonitors();
          final status = CustomerWindowManager.instance.status();
          final currentMonitorIndex = status['monitor'] as int;

          if (monitors.length < 2 && currentMonitorIndex > 0) {
            // Secondary monitor was removed – move to primary
            _log.logWarning(
              'Health: secondary monitor lost – moving window to primary',
            );
            final primary = monitors.first;
            await CustomerWindowManager.instance.moveToMonitor(primary);
          } else if (monitors.length >= 2 && currentMonitorIndex == 0) {
            // Secondary monitor reconnected – move back
            _log.logInfo(
              'Health: secondary monitor reconnected – moving window back',
            );
            final secondary = monitors[1];
            await CustomerWindowManager.instance.moveToMonitor(secondary);
          }
        } catch (e) {
          _log.logError('Health: monitor check failed', e);
        }
      }
    } catch (e, st) {
      _log.logError('Health: unexpected error during check', e, st);
    }
  }
}
