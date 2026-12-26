import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Tanpa ini Android memberi lapisan abu-abu di belakang jam dan baterai.
class DekapStatusBar extends StatelessWidget {
  const DekapStatusBar({super.key, required this.child});

  final Widget child;

  static Widget builder(BuildContext context, Widget? child) =>
      DekapStatusBar(child: child!);

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return AnnotatedRegion(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarBrightness: brightness,
        statusBarIconBrightness:
            brightness == Brightness.light ? Brightness.dark : Brightness.light,
      ),
      child: child,
    );
  }
}
