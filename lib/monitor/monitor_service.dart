import 'dart:ui';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:pos_ranga_cust_screen/services/logging_service.dart';

/// Lightweight model representing a monitor.
class MonitorInfo {
  final int index;
  final bool isPrimary;
  final Size size;
  final Offset position;

  const MonitorInfo({
    required this.index,
    required this.isPrimary,
    required this.size,
    required this.position,
  });

  @override
  String toString() =>
      'Monitor(index=$index, primary=$isPrimary, size=$size, pos=$position)';
}

/// Service that provides monitor information.
class MonitorService {
  MonitorService._();
  static final MonitorService instance = MonitorService._();

  final LoggingService _log = LoggingService.instance;

  /// Returns a list of all connected monitors.
  Future<List<MonitorInfo>> getAllMonitors() async {
    final displays = await screenRetriever.getAllDisplays();
    _log.logInfo('Detected ${displays.length} monitor(s)');
    return displays.asMap().entries.map((entry) {
      final i = entry.key;
      final d = entry.value;
      return MonitorInfo(
        index: i,
        isPrimary: i == 0, // primary is typically the first
        size: d.size,
        position: Offset(d.visiblePosition?.dx ?? 0, d.visiblePosition?.dy ?? 0),
      );
    }).toList();
  }

  /// Returns the secondary (non-primary) monitor.
  /// Throws [StateError] if only one monitor is present.
  Future<MonitorInfo> getSecondaryMonitor() async {
    final monitors = await getAllMonitors();
    if (monitors.length < 2) {
      _log.logError('No second monitor detected');
      throw StateError('No second monitor available');
    }
    return monitors[1];
  }

  /// Returns the primary monitor.
  Future<MonitorInfo> getPrimaryMonitor() async {
    final monitors = await getAllMonitors();
    return monitors.first;
  }
}
