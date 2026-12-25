import 'package:dekap/app/bootstrap.dart';
import 'package:dekap/core/storage/app_storage.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = AppStorage();
  runApp(Bootstrap(open: storage.open, erase: storage.eraseEverything));
}
