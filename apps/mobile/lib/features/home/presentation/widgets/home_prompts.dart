import 'package:dekap/app/routes.dart';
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
              child: const Text('Bayi sudah lahir')),
          TextButton(
              onPressed: () => context.push(Routes.editPhase),
              child: const Text('Ubah perkiraan lahir')),
        ],
      );
}

class BirthWeightCard extends StatelessWidget {
  const BirthWeightCard({super.key, required this.data, required this.missing});

  final BabyData data;
  final List<Baby> missing;

  @override
  Widget build(BuildContext context) => TintedCard(
        title: data.babyCount == 1
            ? 'Lengkapi berat lahir'
            : 'Lengkapi berat lahir ${babyNames(missing)}',
        body: 'Berat lahir bisa memengaruhi waktu vaksin Hepatitis B pertama. '
            'Angkanya biasanya ada di catatan dari bidan atau rumah sakit.',
        children: [
          FilledButton(
              onPressed: () => context.push(Routes.editPhase),
              child: const Text('Isi berat lahir')),
        ],
      );
}
