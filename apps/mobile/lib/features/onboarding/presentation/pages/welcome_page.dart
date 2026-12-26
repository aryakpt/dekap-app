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
      body: SafeArea(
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: DekapSize.iconLg,
                              height: DekapSize.iconLg,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle, color: c.brand),
                              child: DekapMark(
                                  size: DekapSize.iconMd,
                                  parent: DekapPalette.gray0,
                                  child: d.coral.background),
                            ),
                            const SizedBox(width: DekapSpace.s2),
                            Text('dekap',
                                style: DekapType.h3.copyWith(
                                    color: c.foreground, letterSpacing: -0.4)),
                          ],
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        height: 260,
                        width: 300,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              width: 232,
                              height: 232,
                              alignment: Alignment.bottomCenter,
                              decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: d.butter.background),
                              clipBehavior: Clip.antiAlias,
                              child:
                                  const ArtImage(DekapArt.nursing, size: 200),
                            ),
                            Positioned(
                              left: 4,
                              top: 12,
                              child: ArtBubble(DekapArt.cycle,
                                  color: d.sky.background,
                                  size: DekapSize.artMd),
                            ),
                            Positioned(
                              right: 0,
                              bottom: 20,
                              child: ArtBubble(DekapArt.baby,
                                  color: d.coral.background,
                                  size: DekapSize.artLg),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: DekapSpace.s8),
                      Text(
                        'Catatan dari program hamil sampai si kecil tumbuh',
                        textAlign: TextAlign.center,
                        style: DekapType.h1.copyWith(color: c.foreground),
                      ),
                      const SizedBox(height: DekapSpace.s3),
                      Text(
                        'Haid, kehamilan, menyusui, dan berat badan bayi di satu tempat. Bayi prematur dihitung dengan usia koreksi.',
                        textAlign: TextAlign.center,
                        style:
                            DekapType.body.copyWith(color: c.foregroundMuted),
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
                              tint: d.coral),
                          _Pill(
                              icon: Icons.timeline_rounded,
                              label: 'Usia koreksi',
                              tint: d.mint),
                          _Pill(
                              icon: Icons.lock_rounded,
                              label: 'Data di perangkatmu',
                              tint: d.sky),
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
