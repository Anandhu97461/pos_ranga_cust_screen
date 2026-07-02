import 'dart:io';
import 'package:win32_registry/win32_registry.dart';
import 'package:pos_ranga_cust_screen/services/logging_service.dart';

/// Service that registers / unregisters the application for Windows auto-start
/// via the HKCU\Software\Microsoft\Windows\CurrentVersion\Run registry key.
class StartupService {
  StartupService._();
  static final StartupService instance = StartupService._();

  static const String _registryKeyPath =
      r'Software\Microsoft\Windows\CurrentVersion\Run';
  static const String _valueName = 'PosCustomerDisplayAgent';

  /// Adds a registry entry so the executable launches on Windows login.
  Future<bool> enableAutoStart() async {
    try {
      final exePath = Platform.resolvedExecutable;
      final key = Registry.openPath(
        RegistryHive.currentUser,
        path: _registryKeyPath,
        desiredAccessRights: AccessRights.writeOnly,
      );
      key.createValue(RegistryValue(
        _valueName,
        RegistryValueType.string,
        '"$exePath"',
      ));
      key.close();
      LoggingService.instance
          .logInfo('Auto-start enabled for $_valueName at $exePath');
      return true;
    } catch (e, st) {
      LoggingService.instance.logError('Failed to enable auto-start', e, st);
      return false;
    }
  }

  /// Removes the auto-start registry entry.
  Future<bool> disableAutoStart() async {
    try {
      final key = Registry.openPath(
        RegistryHive.currentUser,
        path: _registryKeyPath,
        desiredAccessRights: AccessRights.writeOnly,
      );
      key.deleteValue(_valueName);
      key.close();
      LoggingService.instance.logInfo('Auto-start disabled for $_valueName');
      return true;
    } catch (e, st) {
      LoggingService.instance.logError('Failed to disable auto-start', e, st);
      return false;
    }
  }
}
