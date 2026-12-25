import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Hanya tampil untuk bayi kembar.
class BabyFilter extends ConsumerWidget {
  const BabyFilter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(babyCountProvider);
    if (count < 2) return const SizedBox.shrink();
    final selected = ref.watch(selectedBabyProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: DekapSpace.s4),
      child: Wrap(
        spacing: DekapSpace.s2,
        runSpacing: DekapSpace.s2,
        children: [
          for (var i = 1; i <= count; i++)
            ChoiceChip(
              label: Text('Bayi $i'),
              selected: selected == i,
              onSelected: (_) =>
                  ref.read(selectedBabyProvider.notifier).select(i),
            ),
        ],
      ),
    );
  }
}

class BabyChoice extends StatelessWidget {
  const BabyChoice(
      {super.key,
      required this.count,
      required this.selected,
      required this.onChanged,
      this.allowAll = true});

  final int count;
  final List<int> selected;
  final ValueChanged<List<int>> onChanged;
  final bool allowAll;

  @override
  Widget build(BuildContext context) {
    final all = [for (var i = 1; i <= count; i++) i];
    return Wrap(
      spacing: DekapSpace.s2,
      runSpacing: DekapSpace.s2,
      children: [
        for (final i in all)
          ChoiceChip(
            label: Text('Bayi $i'),
            selected: selected.length == 1 && selected.first == i,
            onSelected: (_) => onChanged([i]),
          ),
        if (allowAll)
          ChoiceChip(
            label: Text(count == 2 ? 'Keduanya' : 'Semua'),
            selected: selected.length == count,
            onSelected: (_) => onChanged(all),
          ),
      ],
    );
  }
}

Future<List<int>?> pickBabies(BuildContext context, WidgetRef ref) async {
  final count = ref.read(babyCountProvider);
  if (count < 2) return const [1];
  return showDialog<List<int>>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('Untuk siapa?'),
      children: [
        for (var i = 1; i <= count; i++)
          SimpleDialogOption(
              onPressed: () => Navigator.pop(context, [i]),
              child: Text('Bayi $i')),
        SimpleDialogOption(
          onPressed: () =>
              Navigator.pop(context, [for (var i = 1; i <= count; i++) i]),
          child: Text(count == 2 ? 'Keduanya' : 'Semua'),
        ),
      ],
    ),
  );
}
