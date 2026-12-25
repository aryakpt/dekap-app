import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final d = context.dekapDecor;
    return Scaffold(
      body: DekapBackdrop(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                        horizontal: DekapLayout.gutter(context),
                        vertical: DekapSpace.s4),
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text('dekap',
                              style: DekapType.h3.copyWith(
                                  color: c.primary, letterSpacing: -0.4)),
                        ),
                        const Spacer(),
                        SizedBox(
                          height: 260,
                          width: 300,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Container(
                                width: 220,
                                height: 220,
                                decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: c.surface.withValues(alpha: 0.7)),
                              ),
                              IconBubble(
                                  icon: Icons.favorite_rounded,
                                  tint: d.clay,
                                  size: 112,
                                  halo: true),
                              Positioned(
                                left: 8,
                                top: 24,
                                child: IconBubble(
                                    icon: Icons.pregnant_woman_rounded,
                                    tint: d.peach,
                                    size: 72),
                              ),
                              Positioned(
                                right: 4,
                                bottom: 28,
                                child: IconBubble(
                                    icon: Icons.child_care_rounded,
                                    tint: d.sage,
                                    size: 80),
                              ),
                              Positioned(
                                right: 36,
                                top: 18,
                                child: IconBubble(
                                    icon: Icons.auto_awesome_rounded,
                                    tint: d.peach,
                                    size: 40),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: DekapSpace.s8),
                        Text(
                          'Untuk setiap langkah,\nsesuai waktunya',
                          textAlign: TextAlign.center,
                          style:
                              DekapType.display.copyWith(color: c.foreground),
                        ),
                        const SizedBox(height: DekapSpace.s3),
                        Text(
                          'Dari program hamil, kehamilan, hingga tumbuh kembang si kecil, termasuk bayi prematur.',
                          textAlign: TextAlign.center,
                          style: DekapType.bodyLg
                              .copyWith(color: c.foregroundMuted),
                        ),
                        const SizedBox(height: DekapSpace.s6),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: DekapSpace.s2,
                          runSpacing: DekapSpace.s2,
                          children: [
                            _Pill(
                                icon: Icons.calendar_month_rounded,
                                label: 'Siklus & masa subur',
                                tint: d.clay),
                            _Pill(
                                icon: Icons.timeline_rounded,
                                label: 'Usia koreksi',
                                tint: d.sage),
                            _Pill(
                                icon: Icons.lock_rounded,
                                label: 'Data di perangkatmu',
                                tint: d.peach),
                          ],
                        ),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                              onPressed: () => context.push(Routes.consent),
                              child: const Text('Mulai')),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.tint});

  final IconData icon;
  final String label;
  final DekapTint tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: DekapSpace.s3, vertical: DekapSpace.s2),
      decoration: BoxDecoration(
        color: tint.background,
        borderRadius: const BorderRadius.all(Radius.circular(DekapRadius.pill)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: DekapSize.iconXs, color: tint.foreground),
          const SizedBox(width: DekapSpace.s1),
          Text(label,
              style: DekapType.caption.copyWith(color: tint.foreground)),
        ],
      ),
    );
  }
}
