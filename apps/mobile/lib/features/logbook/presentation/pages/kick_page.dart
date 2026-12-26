import 'dart:async';

import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/core/widgets/confirm_action.dart';
import 'package:dekap/core/widgets/disclaimer_banner.dart';
import 'package:dekap/core/widgets/try_save.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/care_attention.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_history.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

const kickCounterFromWeek = 28;

class KickPage extends ConsumerStatefulWidget {
  const KickPage({super.key});

  @override
  ConsumerState<KickPage> createState() => _KickPageState();
}

class _KickPageState extends ConsumerState<KickPage> {
  Timer? _ticker;
  bool _finishing = false;
  DateTime? _retryAt;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  DateTime get _now => ref.read(clockProvider)();
  KickTimer? get _timer => ref.read(timersProvider)[LogKind.kick] as KickTimer?;

  void _tick() {
    if (!mounted) return;
    final timer = _timer;
    if (timer == null) return;
    final waiting = _retryAt != null && _now.isBefore(_retryAt!);
    if (timer.isOver(_now) && !_finishing && !waiting) {
      _finish(timer);
    } else {
      setState(() {});
    }
  }

  Future<bool> _finish(KickTimer timer) async {
    _finishing = true;
    final clock = ref.read(clockProvider);
    final saved = await trySave(
        context,
        () => ref
            .read(timersProvider.notifier)
            .finish(LogKind.kick, [timer.finish(_now)]));
    _finishing = false;
    _retryAt = saved ? null : clock().add(const Duration(seconds: 15));
    return saved;
  }

  Future<void> _tap() async {
    final timer = _timer;
    if (timer == null || _finishing) return;
    if (timer.isOver(_now)) {
      await _finish(timer);
      return;
    }
    HapticFeedback.lightImpact();
    final next = timer.tap();
    final saved = await trySave(
        context, () => ref.read(timersProvider.notifier).put(next));
    if (saved && mounted && next.isOver(_now) && !_finishing) {
      if (await _finish(next) && mounted) _offerUndo(next);
    }
  }

  void _offerUndo(KickTimer finished) {
    final timers = ref.read(timersProvider.notifier);
    final logbook = ref.read(logbookProvider.notifier);
    final root = Navigator.of(context, rootNavigator: true).context;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      duration: const Duration(seconds: 8),
      persist: false,
      content: Text('Sesi selesai, ${finished.count} gerakan tercatat.'),
      action: SnackBarAction(
        label: 'Salah ketuk',
        onPressed: () => trySave(root, () async {
          await timers.put(finished.untap());
          await logbook.apply(delete: [finished.finish(finished.deadline).id]);
        }),
      ),
    ));
  }

  Future<void> _untap(KickTimer timer) => _finishing || timer.isOver(_now)
      ? Future.value()
      : trySave(
          context, () => ref.read(timersProvider.notifier).put(timer.untap()));

  Future<void> _stop(KickTimer timer) async {
    final ok = await confirmAction(context,
        title: 'Hentikan hitungan?',
        body: '${timer.count} gerakan akan disimpan sebagai sesi yang '
            'dihentikan lebih awal.',
        confirm: 'Hentikan',
        cancel: 'Lanjut hitung');
    if (ok && mounted && _timer != null && !_finishing) await _finish(_timer!);
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(timersProvider)[LogKind.kick] as KickTimer?;
    final sessions =
        ref.watch(kindLogsProvider(LogKind.kick)).cast<KickSession>();
    final weeks = ref.watch(gestationalWeeksProvider) ?? 0;
    final c = context.dekapColors;
    final latest = sessions.firstOrNull;
    const gap = SizedBox(height: DekapSpace.s4);

    return LogScaffold(
      title: 'Gerakan janin',
      kind: LogKind.kick,
      children: [
        if (timer != null)
          _Counter(
              timer: timer,
              now: _now,
              onTap: _tap,
              onUndo: timer.count == 0 ? null : () => _untap(timer),
              onStop: () => _stop(timer))
        else if (weeks < kickCounterFromWeek)
          LogSummaryCard(
            title: 'Mulai minggu ke-$kickCounterFromWeek',
            value: 'Sekarang minggu ke-$weeks',
            detail: 'Pola gerakan biasanya baru teratur mulai minggu '
                'ke-$kickCounterFromWeek, jadi hitungan dibuka saat itu.',
          )
        else ...[
          DekapSurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    'Pilih saat janin biasanya aktif, lalu duduk atau '
                    'berbaring miring. Ketuk sekali untuk setiap gerakan.',
                    style: DekapType.body.copyWith(color: c.foregroundMuted)),
                gap,
                FilledButton(
                  onPressed: () => trySave(
                      context,
                      () => ref
                          .read(timersProvider.notifier)
                          .put(KickTimer(startedAt: _now))),
                  child: const Text('Mulai hitung'),
                ),
              ],
            ),
          ),
          if (latest != null) ...[
            gap,
            LogSummaryCard(
                title: 'Sesi terakhir',
                value: describeLog(latest),
                detail: logDetail(latest)),
          ],
          if (kickNeedsCare(sessions)) ...[
            gap,
            CareAlert(
                'Gerakan belum mencapai ${KickTimer.target} dalam '
                '${formatDurasi(KickTimer.limit)}. Segera hubungi bidan, '
                'dokter, atau rumah sakit.',
                emergency: true),
          ] else if (latest != null && !latest.reachedTarget) ...[
            gap,
            const CareAlert('Kalau gerakan terasa berkurang dari biasanya, '
                'jangan menunggu. Segera hubungi bidan atau dokter.'),
          ],
        ],
        gap,
        const DisclaimerBanner(
            text: 'Hitungan ini bukan diagnosis. Kalau gerakan terasa '
                'berkurang, hubungi tenaga kesehatan walau target tercapai.'),
        LogHistory(entries: sessions),
      ],
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter(
      {required this.timer,
      required this.now,
      required this.onTap,
      required this.onUndo,
      required this.onStop});

  final KickTimer timer;
  final DateTime now;
  final VoidCallback onTap;
  final VoidCallback? onUndo;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final c = context.dekapColors;
    return Column(
      children: [
        Semantics(
          button: true,
          label: 'Catat satu gerakan, ${timer.count} dari ${KickTimer.target}',
          excludeSemantics: true,
          onTap: onTap,
          child: Material(
            key: const Key('kick-tap'),
            color: c.surface,
            shape: const CircleBorder(),
            clipBehavior: Clip.antiAlias,
            child: FocusRing(
                circle: true,
                child: InkWell(
                  onTap: onTap,
                  child: ProgressRing(
                    progress: timer.count / KickTimer.target,
                    color: c.primary,
                    trackColor: c.primarySubtle,
                    child: FittedBox(
                      child: Column(
                        children: [
                          Text('${timer.count}',
                              style: DekapType.metricXl
                                  .copyWith(color: c.foreground)),
                          Text('dari ${KickTimer.target} gerakan',
                              style: DekapType.bodySm
                                  .copyWith(color: c.foregroundMuted)),
                          Text('Ketuk di sini',
                              style:
                                  DekapType.label.copyWith(color: c.primary)),
                        ],
                      ),
                    ),
                  ),
                )),
          ),
        ),
        const SizedBox(height: DekapSpace.s4),
        Text(
            '${formatStopwatch(now.difference(timer.startedAt))} · batas '
            '${formatDurasi(KickTimer.limit)}',
            style: DekapType.bodyStrong.copyWith(color: c.foreground)),
        const SizedBox(height: DekapSpace.s2),
        OutlinedButton(
            onPressed: onUndo, child: const Text('Salah ketuk, kurangi 1')),
        const SizedBox(height: DekapSpace.s2),
        TextButton(onPressed: onStop, child: const Text('Hentikan')),
      ],
    );
  }
}
