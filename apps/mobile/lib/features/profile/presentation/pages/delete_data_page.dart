import 'package:dekap/app/routes.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class DeleteDataPage extends ConsumerWidget {
  const DeleteDataPage({super.key});

  static const _items = [
    ('Profil', 'Data fase sekarang, data bayi, dan izin data kesehatan'),
    ('Riwayat', 'Fase sebelumnya dan perubahan perkiraan lahir'),
    ('Catatan haid', 'Semua tanggal haid yang pernah kamu catat'),
    (
      'Catatan harian',
      'Semua isi tab Catat dari setiap fase, termasuk daftar persiapan dan target'
    ),
    ('Jadwal', 'Janji kontrol, pengaturan pengingat, dan notifikasinya'),
    ('Kunci enkripsi', 'Kunci di HP ini yang dipakai untuk membuka datamu'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    return OnboardingScaffold(
      title: 'Hapus semua data',
      description:
          'Data Dekap hanya tersimpan di HP ini. Setelah dihapus, datamu tidak '
          'bisa dikembalikan, dan Dekap mulai lagi dari awal.',
      primaryLabel: 'Lanjut',
      onPrimary: () => _confirm(context, ref),
      children: [
        const SectionHeader('Yang akan dihapus'),
        const SizedBox(height: DekapSpace.s3),
        DekapSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (title, detail)) in _items.indexed) ...[
                if (i > 0) const SizedBox(height: DekapSpace.s4),
                MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: DekapType.label.copyWith(color: c.foreground)),
                      const SizedBox(height: DekapSpace.s1),
                      Text(detail,
                          style: DekapType.bodySm
                              .copyWith(color: c.foregroundMuted)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: DekapSpace.s4),
        OutlinedButton(
            onPressed: () => context.push(Routes.report),
            child: const Text('Simpan catatan sebagai PDF dulu')),
      ],
    );
  }

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final erase = ref.read(eraseAllDataProvider);
    final ok = await confirmAction(
      context,
      title: 'Hapus semua data sekarang?',
      body: 'Semua data Dekap di HP ini akan hilang dan tidak bisa '
          'dikembalikan.',
      confirm: 'Ya, hapus semua',
      destructive: true,
    );
    if (ok) await erase();
  }
}
