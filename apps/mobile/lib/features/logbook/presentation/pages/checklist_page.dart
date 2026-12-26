import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const _items = {
  'consultation': 'Konsultasi dengan bidan atau dokter',
  'lab': 'Cek laboratorium sesuai anjuran',
  'vaccine': 'Cek status vaksin',
  'folic_acid': 'Mulai minum asam folat',
  'medication': 'Tanyakan keamanan obat yang rutin diminum',
  'smoking': 'Hindari rokok, asap rokok, dan alkohol',
};

class ChecklistPage extends ConsumerWidget {
  const ChecklistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final done = ref.watch(checklistProvider);
    return LogScaffold(
      title: 'Persiapan hamil',
      children: [
        DekapSurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: DekapSpace.s2),
          child: Column(
            children: [
              for (final MapEntry(:key, :value) in _items.entries)
                FocusRing(
                    child: CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(value),
                  value: done.contains(key),
                  onChanged: (v) => trySave(
                      context,
                      () => ref
                          .read(checklistProvider.notifier)
                          .toggle(key, v ?? false)),
                )),
            ],
          ),
        ),
        const SizedBox(height: DekapSpace.s4),
        const DisclaimerBanner(
            text: 'Daftar ini pengingat umum. Kebutuhanmu bisa berbeda, '
                'tanyakan ke tenaga kesehatan.'),
      ],
    );
  }
}
