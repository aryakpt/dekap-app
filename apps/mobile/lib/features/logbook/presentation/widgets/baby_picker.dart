import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Hanya tampil untuk bayi kembar.
class BabyFilter extends ConsumerWidget {
  const BabyFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final babies = ref.watch(babiesProvider);
    if (babies.length < 2) return const SizedBox.shrink();
    final selected = ref.watch(selectedBabyProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: DekapSpace.s4),
      child: Wrap(
        spacing: DekapSpace.s2,
        runSpacing: DekapSpace.s2,
        children: [
          for (final baby in babies)
            ChoiceChip(
              label: Text(baby.label),
              selected: selected == baby.number,
              onSelected: (_) =>
                  ref.read(selectedBabyProvider.notifier).select(baby.number),
            ),
        ],
      ),
    );
  }
}

class BabyChoice extends StatelessWidget {
  const BabyChoice(
      {super.key,
      required this.babies,
      required this.selected,
      required this.onChanged,
      this.allowAll = true});

  final List<Baby> babies;
  final List<int> selected;
  final ValueChanged<List<int>> onChanged;
  final bool allowAll;

  @override
  Widget build(BuildContext context) {
    final all = [for (final b in babies) b.number];
    return Wrap(
      spacing: DekapSpace.s2,
      runSpacing: DekapSpace.s2,
      children: [
        for (final baby in babies)
          ChoiceChip(
            label: Text(baby.label),
            selected: selected.length == 1 && selected.first == baby.number,
            onSelected: (_) => onChanged([baby.number]),
          ),
        if (allowAll)
          ChoiceChip(
            label: Text(allBabiesLabel(babies)),
            selected: selected.length == babies.length,
            onSelected: (_) => onChanged(all),
          ),
      ],
    );
  }
}

String allBabiesLabel(List<Baby> babies) =>
    babies.length == 2 ? 'Keduanya' : 'Semua';

Future<List<int>?> pickBabies(BuildContext context, WidgetRef ref) async {
  final babies = ref.read(babiesProvider);
  if (babies.length < 2) return [babies.first.number];
  return showDialog<List<int>>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Untuk siapa?'),
      children: [
        for (final baby in babies)
          SimpleDialogOption(
              onPressed: () => Navigator.pop(context, [baby.number]),
              child: Text(baby.label)),
        SimpleDialogOption(
          onPressed: () =>
              Navigator.pop(context, [for (final b in babies) b.number]),
          child: Text(allBabiesLabel(babies)),
        ),
      ],
    ),
  );
}
