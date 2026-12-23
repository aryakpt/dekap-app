import 'package:flutter/material.dart';

import 'design_system/design_system.dart';
import 'design_system/preview/design_system_preview.dart';

void main() => runApp(const DekapApp());

class DekapApp extends StatefulWidget {
  const DekapApp({super.key});

  @override
  State<DekapApp> createState() => _DekapAppState();
}

class _DekapAppState extends State<DekapApp> {
  ThemeMode _mode = ThemeMode.system;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dekap',
      debugShowCheckedModeBanner: false,
      theme: DekapTheme.light,
      darkTheme: DekapTheme.dark,
      themeMode: _mode,
      home: DesignSystemPreview(
        themeMode: _mode,
        onThemeModeChanged: (m) => setState(() => _mode = m),
      ),
    );
  }
}
