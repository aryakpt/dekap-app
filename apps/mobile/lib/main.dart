import 'package:dekap/app/bootstrap.dart';
import 'package:dekap/core/notifications/local_notification_gateway.dart';
import 'package:dekap/core/storage/app_storage.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final notifications = LocalNotificationGateway();
  final storage = AppStorage(onErase: notifications.cancelAll);
  runApp(Bootstrap(
      open: storage.open,
      erase: storage.eraseEverything,
      notifications: notifications));
}
