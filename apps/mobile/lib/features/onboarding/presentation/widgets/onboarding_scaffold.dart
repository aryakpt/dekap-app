import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';

class OnboardingScaffold extends StatelessWidget {
  const OnboardingScaffold({
    super.key,
    this.step,
    this.totalSteps = 4,
    this.hero,
    required this.title,
    this.description,
    required this.children,
    required this.primaryLabel,
    required this.onPrimary,
  });

  final int? step;
  final int totalSteps;
  final Widget? hero;
  final String title;
  final String? description;
  final List<Widget> children;
  final String primaryLabel;
  final VoidCallback? onPrimary;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final gutter = DekapLayout.gutter(context);
    final canPop = Navigator.of(context).canPop();
    return Scaffold(
      extendBody: true,
      bottomNavigationBar: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                gutter, DekapSpace.s2, gutter, DekapSpace.s4),
            child:
                FilledButton(onPressed: onPrimary, child: Text(primaryLabel)),
          ),
        ),
      ),
      body: DekapBackdrop(
        intensity: 0.7,
        calm: true,
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                    DekapSpace.s3, DekapSpace.s2, DekapSpace.s3, 0),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: DekapSize.touchMin,
                      child: canPop ? const _BackButton() : null,
                    ),
                    Expanded(
                        child: Center(
                            child: step == null
                                ? null
                                : StepDots(current: step!, total: totalSteps))),
                    const SizedBox.square(dimension: DekapSize.touchMin),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(
                      horizontal: gutter, vertical: DekapSpace.s6),
                  children: [
                    if (hero != null) ...[
                      hero!,
                      const SizedBox(height: DekapSpace.s6)
                    ],
                    Text(title,
                        style: DekapType.h2.copyWith(color: c.foreground)),
                    if (description != null) ...[
                      const SizedBox(height: DekapSpace.s2),
                      Text(description!,
                          style: DekapType.bodySm
                              .copyWith(color: c.foregroundMuted)),
                    ],
                    const SizedBox(height: DekapSpace.s6),
                    ...children,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Material(
      color: c.surface,
      shape: const CircleBorder(),
      elevation: 0,
      child: IconButton(
        tooltip: 'Kembali',
        onPressed: () => Navigator.of(context).maybePop(),
        icon: Icon(Icons.arrow_back_rounded, color: c.foreground),
      ),
    );
  }
}
