import 'dart:io';
import 'package:logger/logger.dart';

/// Singleton service for structured file + console logging.
class LoggingService {
  LoggingService._internal();
  static final LoggingService instance = LoggingService._internal();

  late final Logger _logger;
  late final File _logFile;

  /// Initialise the logger and ensure the log directory exists.
  Future<void> init() async {
    final appData = Platform.environment['APPDATA'] ?? '.';
    final logDir = Directory('$appData\\PosCustomerDisplayAgent\\logs');
    if (!await logDir.exists()) {
      await logDir.create(recursive: true);
    }
    _logFile = File('${logDir.path}\\app.log');
    final fileOutput = FileOutput(file: _logFile);
    _logger = Logger(
      printer: PrettyPrinter(
        methodCount: 0,
        dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
      ),
      output: MultiOutput([ConsoleOutput(), fileOutput]),
    );
    logInfo('Logging initialised – writing to ${_logFile.path}');
  }

  void logInfo(String message) => _logger.i(message);

  void logWarning(String message) => _logger.w(message);

  void logError(String message, [Object? error, StackTrace? stack]) =>
      _logger.e(message, error: error, stackTrace: stack);

  /// Retrieve the last [lines] lines from the log file.
  Future<String> readRecentLogs({int lines = 100}) async {
    if (!await _logFile.exists()) return '';
    final allLines = await _logFile.readAsLines();
    final start = (allLines.length - lines).clamp(0, allLines.length);
    return allLines.sublist(start).join('\n');
  }
}
