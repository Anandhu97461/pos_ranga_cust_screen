import 'dart:io';
import 'package:system_tray/system_tray.dart';
import 'package:pos_ranga_cust_screen/services/logging_service.dart';
import 'package:pos_ranga_cust_screen/window/window_manager.dart';

/// Singleton service managing the Windows system tray icon and context menu.
class SystemTrayService {
  SystemTrayService._internal();
  static final SystemTrayService instance = SystemTrayService._internal();

  final SystemTray _systemTray = SystemTray();
  final LoggingService _log = LoggingService.instance;

  /// Initialise the system tray icon and configure the context menu.
  Future<void> init() async {
    try {
      // 1. Initialise the system tray with our asset icon
      await _systemTray.initSystemTray(
        title: "POS Customer Display Agent",
        iconPath: "assets/app_icon.ico",
      );

      // 2. Create the context menu
      final Menu menu = Menu();
      await menu.buildFrom([
        MenuItemLabel(
          label: 'POS Customer Display Agent',
          enabled: false,
        ),
        MenuSeparator(),
        MenuItemLabel(
          label: 'Close Customer Window',
          onClicked: (menuItem) async {
            _log.logInfo('System Tray: Close Customer Window clicked');
            await CustomerWindowManager.instance.close();
          },
        ),
        MenuItemLabel(
          label: 'Exit Agent',
          onClicked: (menuItem) {
            _log.logInfo('System Tray: Exit Agent clicked');
            exit(0);
          },
        ),
      ]);

      // 3. Set the context menu
      await _systemTray.setContextMenu(menu);

      // 4. Register event handlers (optional, for left/right click behaviour)
      _systemTray.registerSystemTrayEventHandler((eventName) {
        if (eventName == kSystemTrayEventClick) {
          _systemTray.popUpContextMenu();
        } else if (eventName == kSystemTrayEventRightClick) {
          _systemTray.popUpContextMenu();
        }
      });

      _log.logInfo('System tray successfully initialised');
    } catch (e, st) {
      _log.logError('Failed to initialise system tray', e, st);
    }
  }
}
