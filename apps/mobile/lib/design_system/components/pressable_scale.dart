import 'package:dekap/design_system/dekap_theme.dart';
import 'package:dekap/design_system/tokens/dekap_primitives.dart';
import 'package:material_ui/material_ui.dart';

class PressableScale extends StatefulWidget {
  const PressableScale({super.key, required this.child});

  final Widget child;

  @override
  State<PressableScale> createState() => _PressableScaleState();
}

class _PressableScaleState extends State<PressableScale> {
  bool _pressed = false;

  void _set(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _pressed ? 0.92 : 1,
          duration: DekapMotion.duration(context, DekapDuration.fast),
          curve: DekapEasing.standard,
          child: widget.child,
        ),
      );
}
