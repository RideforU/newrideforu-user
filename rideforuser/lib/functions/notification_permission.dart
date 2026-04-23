import 'package:permission_handler/permission_handler.dart';

class NotificationPermissionHandler {
  static Future<bool> requestNotificationPermission() async {
    final status = await Permission.notification.request();
    return status.isGranted;
  }

  static Future<void> checkAndRequestNotificationPermission() async {
    final status = await Permission.notification.status;
    if (status.isDenied) {
      await requestNotificationPermission();
    }
  }
}
