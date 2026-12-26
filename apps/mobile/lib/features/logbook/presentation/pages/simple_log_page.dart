import 'package:dekap/app/routes.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/care_attention.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/baby_picker.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_history.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SimpleLogPage extends ConsumerWidget {
  const SimpleLogPage({super.key, required this.kind});

  final LogKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(kindLogsProvider(kind));
    const gap = SizedBox(height: DekapSpace.s4);
    return LogScaffold(
      title: kind.label,
      kind: kind,
      primaryLabel:
          'Catat ${kind.label[0].toLowerCase()}${kind.label.substring(1)}',
      onPrimary: () => context.push(Routes.logForm(kind.name)),
      children: [
        if (kind.perBaby) const BabyFilter(),
        ClockBuilder(
            builder: (context, now) => _summary(context, ref, entries, now)),
        if (kind == LogKind.diaper)
          if (worryingStool(entries.cast<Diaper>(),
                  birthDate: ref.watch(babyBirthDateProvider))
              case final color?) ...[
            gap,
            CareAlert('Tinja berwarna ${color.label.toLowerCase()} '
                '${color == StoolColor.black ? 'setelah usia $meconiumDays hari ' : ''}'
                'perlu diperiksa. Segera hubungi bidan atau dokter. '
                '${color == StoolColor.black ? 'Beri tahu juga kalau bayi minum zat besi. ' : ''}'
                'Sumber: American Academy of Pediatrics.'),
          ],
        if (kind == LogKind.testResult && _testPackPositive(entries)) ...[
          gap,
          const _PositiveTestCard(),
        ],
        if (_note case final note?) ...[gap, DisclaimerBanner(text: note)],
        LogHistory(entries: entries),
      ],
    );
  }

  Widget _summary(BuildContext context, WidgetRef ref, List<LogEntry> entries,
      DateTime now) {
    if (kind == LogKind.diaper) {
      final s = diapersLast24Hours(entries.cast<Diaper>(), now);
      return LogSummaryCard(
          title: '24 jam terakhir',
          value: '${s.wet} basah · ${s.dirty} kotor',
          detail: 'Popok campur dihitung di keduanya.');
    }
    if (kind == LogKind.pumping) {
      final today = entries.cast<Pumping>().where((p) => isSameDay(p.at, now));
      return LogSummaryCard(
          title: 'Hari ini',
          value: '${today.fold(0, (sum, p) => sum + p.totalMl)} ml',
          detail: '${today.length} sesi',
          action: TextButton(
              style: DekapButtonStyles.inline,
              onPressed: () =>
                  context.push(Routes.logKind(LogKind.milkBag.name)),
              child: const Text('Lihat stok ASI perah')));
    }
    final latest = entries.firstOrNull;
    return LogSummaryCard(
        title: 'Terakhir',
        value: latest == null ? 'Belum ada' : describeLog(latest),
        detail: latest == null ? null : formatTanggalLengkap(latest.at));
  }

  static bool _testPackPositive(List<LogEntry> entries) =>
      entries
          .cast<TestResult>()
          .where((t) => t.test == HomeTest.pregnancy)
          .firstOrNull
          ?.result ==
      HomeTestResult.positive;

  String? get _note => switch (kind) {
        LogKind.growth =>
          'Perubahan berat bayi perlu dibaca bersama tenaga kesehatan.',
        LogKind.temperature =>
          'Suhu basal adalah suhu tubuh saat baru bangun tidur. Ukur setiap '
              'pagi sebelum turun dari tempat tidur. '
              'Hasilnya bukan diagnosis dan bukan alat kontrasepsi.',
        LogKind.testResult ||
        LogKind.symptom =>
          'Catatan ini bukan diagnosis. Diskusikan dengan tenaga kesehatan.',
        _ => null,
      };
}

class _PositiveTestCard extends StatelessWidget {
  const _PositiveTestCard();

  @override
  Widget build(BuildContext context) {
    final tint = context.dekapDecor.mint;
    return Semantics(
      liveRegion: true,
      child: DekapSurfaceCard(
        color: tint.background,
        elevated: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Test pack terakhir positif',
                style: DekapType.title.copyWith(color: tint.foreground)),
            const SizedBox(height: DekapSpace.s1),
            Text(
                'Periksakan ke bidan atau dokter untuk memastikan. Setelah '
                'itu, Dekap bisa mengikuti kehamilanmu.',
                style: DekapType.bodySm.copyWith(color: tint.foreground)),
            const SizedBox(height: DekapSpace.s4),
            FilledButton(
                onPressed: () =>
                    context.push(Routes.switchPhaseData(Phase.hamil.name)),
                child: const Text('Ganti ke fase Hamil')),
          ],
        ),
      ),
    );
  }
}
