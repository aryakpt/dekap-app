import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/presentation/widgets/baby_picker.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/report/domain/entities/report_source.dart';
import 'package:dekap/features/report/domain/usecases/report_entries.dart';
import 'package:dekap/features/report/presentation/mappers/build_report.dart';
import 'package:dekap/features/report/presentation/providers/report_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

enum _Range {
  week('7 hari', 7),
  month('30 hari', 30),
  quarter('90 hari', 90),
  all('Semua', null),
  custom('Pilih tanggal', null);

  const _Range(this.label, this.days);
  final String label;
  final int? days;
}

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key, this.memory});

  /// Waktu Kenangan ditutup; kosong berarti fase biasa.
  final DateTime? memory;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  int _index = 0;
  int? _baby;
  _Range? _range;
  DateTimeRange? _custom;
  final _excluded = <LogKind>{};
  bool _withPeriods = true;
  bool _withNote = false;
  bool _working = false;

  /// Masa yang sudah lewat biasanya ingin dibaca seutuhnya.
  _Range _rangeOf(ReportSource source) =>
      _range ?? (source.isCurrent ? _Range.month : _Range.all);

  ReportRequest _request(ReportSource source, {bool everything = false}) {
    final range = _rangeOf(source);
    final custom = range == _Range.custom ? _custom : null;
    final babies = source.babies;
    return ReportRequest(
      source: source,
      from: custom?.start ??
          (range.days == null
              ? null
              : addDays(source.lastDay, 1 - range.days!)),
      to: custom?.end ?? source.lastDay,
      baby: babies.isEmpty ? null : _baby ?? babies.first.number,
      excluded: everything ? const {} : {..._excluded},
      withPeriods: everything || _withPeriods,
      withNote: _withNote,
    );
  }

  Future<void> _pick(_Range range, ReportSource source) async {
    if (range != _Range.custom) return setState(() => _range = range);
    final first = DateTime(source.lastDay.year - 10);
    final picked = await showDateRangePicker(
        context: context,
        firstDate: first,
        lastDate: source.lastDay,
        currentDate: ref.read(todayProvider),
        initialDateRange: _custom);
    if (picked == null || !mounted) return;
    setState(() {
      _range = range;
      _custom = picked;
    });
  }

  Future<void> _share(ReportRequest request) async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    setState(() => _working = true);
    try {
      await ref.read(sharePdfProvider)(request);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(
          content: Text('PDF belum jadi. Pastikan memori HP tidak penuh, lalu '
              'coba lagi.')));
    }
    if (mounted) setState(() => _working = false);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    final sources = ref.watch(reportSourcesProvider(widget.memory));
    if (sources.isEmpty) {
      return LogScaffold(title: 'Buat PDF', children: [
        Text('Tidak ada yang tersimpan di sini.',
            style: DekapType.body.copyWith(color: c.foregroundMuted)),
      ]);
    }
    final source = sources[_index.clamp(0, sources.length - 1)];
    final available = _request(source, everything: true);
    final counts = <LogKind, int>{};
    for (final e in reportEntries(available)) {
      counts[e.kind] = (counts[e.kind] ?? 0) + 1;
    }
    final periods = reportPeriods(available).length;
    final request = _request(source);
    final hasContent = source.loss != null ||
        reportEntries(request).isNotEmpty ||
        reportPeriods(request).isNotEmpty;
    final range = _rangeOf(source);

    return LogScaffold(
      title: 'Buat PDF',
      primaryLabel: _working ? 'Menyiapkan PDF…' : 'Buat dan bagikan',
      onPrimary: _working || !hasContent ? null : () => _share(request),
      children: [
        Text(
            source.loss != null
                ? 'Simpan catatan ini di luar Dekap, kalau kamu mau.'
                : 'Ringkasan dan catatan harianmu, untuk dibawa ke dokter atau '
                    'bidan.',
            style: DekapType.body.copyWith(color: c.foregroundMuted)),
        if (sources.length > 1) ...[
          const LogSectionTitle('Fase'),
          _Card(
            child: RadioGroup<int>(
              groupValue: _index,
              onChanged: (i) => setState(() {
                _index = i!;
                _baby = null;
                _range = null;
                _custom = null;
              }),
              child: Column(children: [
                for (final (i, s) in sources.indexed)
                  FocusRing(
                    child: RadioListTile<int>(
                      contentPadding: EdgeInsets.zero,
                      value: i,
                      title: Text(s.records.last.phase.label),
                      subtitle: Text(s.isCurrent
                          ? 'Fase sekarang'
                          : 'Sampai ${formatTanggal(s.lastDay)}'),
                    ),
                  ),
              ]),
            ),
          ),
        ],
        if (source.babies.length > 1) ...[
          const LogSectionTitle('Bayi'),
          BabyChoice(
            babies: source.babies,
            selected: [request.baby!],
            allowAll: false,
            onChanged: (babies) => setState(() => _baby = babies.single),
          ),
        ],
        const LogSectionTitle('Rentang waktu'),
        Wrap(
          spacing: DekapSpace.s2,
          runSpacing: DekapSpace.s2,
          children: [
            for (final r in _Range.values)
              ChoiceChip(
                label: Text(r.label),
                selected: range == r,
                onSelected: (_) => _pick(r, source),
              ),
          ],
        ),
        const SizedBox(height: DekapSpace.s2),
        Text(
            request.from == null
                ? 'Semua catatan sampai ${formatTanggal(request.to)}'
                : formatRentang(request.from!, request.to),
            style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
        const LogSectionTitle('Isi PDF'),
        if (counts.isEmpty && periods == 0)
          Text('Tidak ada catatan di rentang ini.',
              style: DekapType.body.copyWith(color: c.foregroundMuted)),
        if (counts.isNotEmpty || periods > 0 || _noteOf(source).isNotEmpty)
          _Card(
            child: Column(children: [
              if (periods > 0)
                _Check(
                  title: 'Haid',
                  detail: '$periods catatan',
                  value: _withPeriods,
                  onChanged: (on) => setState(() => _withPeriods = on),
                ),
              for (final kind in LogKind.values)
                if (counts[kind] case final count?)
                  _Check(
                    title: kind.label,
                    detail: '$count catatan',
                    value: !_excluded.contains(kind),
                    onChanged: (on) => setState(() =>
                        on ? _excluded.remove(kind) : _excluded.add(kind)),
                  ),
              if (_noteOf(source).isNotEmpty)
                _Check(
                  title: 'Catatan pribadi',
                  detail: 'Yang kamu tulis saat menutup catatan ini',
                  value: _withNote,
                  onChanged: (on) => setState(() => _withNote = on),
                ),
            ]),
          ),
        const SizedBox(height: DekapSpace.s6),
        const DisclaimerBanner(
            text: 'PDF ini tidak terkunci. Siapa pun yang menerima filenya '
                'bisa membaca data kesehatan di dalamnya, jadi kirim hanya ke '
                'orang yang kamu percaya.'),
      ],
    );
  }
}

String _noteOf(ReportSource source) => source.loss?.note ?? '';

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DekapSurfaceCard(
      padding: const EdgeInsets.symmetric(
          horizontal: DekapSpace.s4, vertical: DekapSpace.s2),
      child: child);
}

class _Check extends StatelessWidget {
  const _Check(
      {required this.title,
      required this.detail,
      required this.value,
      required this.onChanged});

  final String title;
  final String detail;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => FocusRing(
        child: CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(title),
          subtitle: Text(detail),
          value: value,
          onChanged: (on) => onChanged(on!),
        ),
      );
}
