import 'package:dekap/app/routes.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/home/presentation/widgets/tinted_card.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class OverdueCard extends StatelessWidget {
  const OverdueCard({super.key, required this.days});

  final int days;

  @override
  Widget build(BuildContext context) => TintedCard(
        title: 'Apakah bayi sudah lahir?',
        body: 'Perkiraan lahir sudah lewat $days hari. Kalau belum lahir, '
            'tanyakan ke bidan atau dokter kapan kamu perlu diperiksa lagi.',
        children: [
          FilledButton(
              onPressed: () => context.push(Routes.birth),
              child:
                  const Text('Bayi sudah lahir', textAlign: TextAlign.center)),
          const SizedBox(height: DekapSpace.s2),
          OutlinedButton(
              onPressed: () => context.push(Routes.editPhase),
              child: const Text('Ubah perkiraan lahir',
                  textAlign: TextAlign.center)),
        ],
      );
}

class BirthWeightCard extends StatelessWidget {
  const BirthWeightCard({super.key, required this.data, required this.missing});

  final BabyData data;
  final List<Baby> missing;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Semantics(
      button: true,
      child: DekapSurfaceCard(
        onTap: () => context.push(Routes.editPhase),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                      data.babyCount == 1
                          ? 'Isi berat lahir'
                          : 'Isi berat lahir ${babyNames(missing)}',
                      style:
                          DekapType.bodyStrong.copyWith(color: c.foreground)),
                  const SizedBox(height: DekapSpace.half),
                  Text('Bisa memengaruhi waktu vaksin Hepatitis B pertama.',
                      style:
                          DekapType.bodySm.copyWith(color: c.foregroundMuted)),
                ],
              ),
            ),
            const SizedBox(width: DekapSpace.s3),
            Icon(DekapIcons.caretRight, color: c.foregroundMuted),
          ],
        ),
      ),
    );
  }
}
