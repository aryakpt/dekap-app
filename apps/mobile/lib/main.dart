import 'package:dekap/app/bootstrap.dart';
import 'package:dekap/core/storage/app_storage.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = AppStorage();
  runApp(Bootstrap(open: storage.open, erase: storage.eraseEverything));
}
