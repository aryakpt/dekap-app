import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status.isCompleted) widget.onDone();
    });
  late final _text = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.1, 0.5, curve: DekapEasing.enter));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final duration = DekapMotion.duration(context, DekapDuration.splash);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _controller
        ..duration = duration
        ..forward();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Center(
            child: Container(
              width: DekapSize.splashMark,
              height: DekapSize.splashMark,
              decoration: BoxDecoration(shape: BoxShape.circle, color: c.brand),
              child: const DekapMark(
                  size: DekapSize.splashMark,
                  parent: DekapPalette.gray0,
                  child: DekapPalette.coral100),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.all(DekapSpace.s5),
              child: FadeTransition(
                opacity: _text,
                child: Column(
                  children: [
                    Text('dekap',
                        style: DekapType.display.copyWith(color: c.foreground)),
                    const SizedBox(height: DekapSpace.s1),
                    Text('Dari program hamil sampai si kecil tumbuh',
                        textAlign: TextAlign.center,
                        style: DekapType.bodySm
                            .copyWith(color: c.foregroundMuted)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
