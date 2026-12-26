import 'package:dekap/app/routes.dart';
import 'package:dekap/core/utils/formatters.dart';
import 'package:dekap/design_system/design_system.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/usecases/daily_summary.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/logbook/presentation/widgets/baby_picker.dart';
import 'package:dekap/features/logbook/presentation/widgets/clock_builder.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_scaffold.dart';
import 'package:dekap/features/logbook/presentation/widgets/log_style.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/schedule/domain/entities/appointment.dart';
import 'package:dekap/features/schedule/domain/usecases/immunization_plan.dart';
import 'package:dekap/features/schedule/domain/usecases/plan_reminders.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:dekap/features/schedule/presentation/widgets/notification_status.dart';
import 'package:dekap/features/schedule/presentation/widgets/visit_summary.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class SchedulePage extends ConsumerWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final phase = ref.watch(savedProfileProvider)?.phase;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ClockBuilder(
          builder: (context, now) => ListView(
            padding: EdgeInsets.fromLTRB(
                DekapLayout.gutter(context),
                DekapSpace.s4,
                DekapLayout.gutter(context),
                DekapSpace.s10 + MediaQuery.paddingOf(context).bottom),
            children: [
              Semantics(
                header: true,
                child: Text('Jadwal',
                    style: DekapType.h2.copyWith(color: c.foreground)),
              ),
              const SizedBox(height: DekapSpace.s4),
              const NotificationStatus(),
              _Today(now: now),
              _Appointments(now: now),
              if (phase == Phase.melahirkan) const _Immunization(),
              if (phase != Phase.pemulihan) ...[
                const LogSectionTitle('Pengingat'),
                _NavCard(
                  title: 'Atur pengingat',
                  detail: phase == Phase.melahirkan
                      ? 'Imunisasi, stok ASI perah, dan target minum'
                      : 'Asam folat, tablet tambah darah, dan vitamin',
                  onTap: () => context.push(Routes.reminders),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard(
      {required this.title,
      required this.detail,
      required this.onTap,
      this.leading});

  final String title;
  final String detail;
  final VoidCallback onTap;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => FocusRing(
        radius: DekapComponentSize.cardRadius,
        child: DekapSurfaceCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            onTap: onTap,
            leading: leading,
            title: Text(title),
            subtitle: Text(detail),
            trailing: const Icon(DekapIcons.caretRight),
          ),
        ),
      );
}

/// Isi lengkap dari notifikasi yang teksnya dibuat umum.
class _Today extends ConsumerWidget {
  const _Today({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(reminderSettingsProvider);
    final logs = ref.watch(activeLogsProvider);
    final data = ref.watch(savedProfileProvider)?.data;
    final items = <(LogKind, String, String)>[];
    if (data is PromilData || data is PregnancyData) {
      final taken = {
        for (final i in logs.whereType<SupplementIntake>())
          if (isSameDay(i.at, now)) i.type
      };
      for (final MapEntry(:key, :value) in settings.supplements.entries) {
        if (taken.contains(key)) continue;
        items.add((
          LogKind.supplement,
          key.label,
          'Belum dicatat hari ini, pengingat ${formatJam(atMinute(now, value))}'
        ));
      }
    }
    if (data is BabyData) {
      if (settings.milkExpiry) {
        final soon = logs.whereType<MilkBag>().where((b) =>
            b.isStored &&
            !b.isExpired(now) &&
            b.expiresAt.difference(now) <= const Duration(days: 1));
        for (final bag in soon) {
          items.add((
            LogKind.milkBag,
            'ASI perah ${bag.ml} ml',
            'Kedaluwarsa ${isSameDay(bag.expiresAt, now) ? 'hari ini' : 'besok'} '
                'pukul ${formatJam(bag.expiresAt)}'
          ));
        }
      }
      if (settings.milkTarget != null) {
        final rest =
            remainingMilk(data, ref.watch(milkTargetsProvider), logs, now);
        if (rest.isNotEmpty) {
          items.add(
              (LogKind.bottle, 'Target minum', describeRemaining(data, rest)));
        }
      }
    }
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Hari ini'),
        const SizedBox(height: DekapSpace.s3),
        for (final (kind, title, detail) in items)
          Padding(
            padding: const EdgeInsets.only(bottom: DekapSpace.s2),
            child: _NavCard(
              leading: ArtBubble(logArt(kind),
                  color: logTint(context, kind).background),
              title: title,
              detail: detail,
              onTap: () => context.push(Routes.logKind(kind.name)),
            ),
          ),
        const SizedBox(height: DekapSpace.s6),
      ],
    );
  }
}

class _Appointments extends ConsumerStatefulWidget {
  const _Appointments({required this.now});

  final DateTime now;

  @override
  ConsumerState<_Appointments> createState() => _AppointmentsState();
}

class _AppointmentsState extends ConsumerState<_Appointments> {
  bool _showPast = false;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(activeAppointmentsProvider);
    final upcoming = all.where((a) => !a.at.isBefore(widget.now)).toList();
    final past = all.where((a) => a.at.isBefore(widget.now)).toList();
    final pregnant =
        ref.watch(savedProfileProvider.select((p) => p?.phase)) == Phase.hamil;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Kontrol dan janji'),
        const SizedBox(height: DekapSpace.s3),
        if (upcoming.isEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: DekapSpace.s3),
            child: Text(
                pregnant
                    ? 'Belum ada jadwal. Tambahkan tanggal kontrol berikutnya '
                        'dari bidan atau dokter.'
                    : 'Belum ada jadwal.',
                style: DekapType.body
                    .copyWith(color: context.dekapColors.foregroundMuted)),
          ),
        for (final a in upcoming) _AppointmentTile(a),
        OutlinedButton.icon(
          onPressed: () => context.push(Routes.appointment),
          icon: const Icon(DekapIcons.plusBold, size: DekapSize.iconSm),
          label: const Text('Tambah jadwal'),
        ),
        if (past.isNotEmpty)
          TextButton(
            onPressed: () => setState(() => _showPast = !_showPast),
            child: Text(_showPast
                ? 'Sembunyikan yang sudah lewat'
                : 'Lihat ${past.length} yang sudah lewat'),
          ),
        if (_showPast)
          for (final a in past.reversed) _AppointmentTile(a),
      ],
    );
  }
}

class _AppointmentTile extends ConsumerWidget {
  const _AppointmentTile(this.appointment);

  final Appointment appointment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = appointment;
    final babies = ref.watch(babiesProvider);
    return Padding(
      padding: const EdgeInsets.only(bottom: DekapSpace.s2),
      child: _NavCard(
        title: a.title,
        detail: [
          '${formatTanggalLengkap(a.at)}, ${formatJam(a.at)}',
          if (babies.length > 1)
            for (final b in babies)
              if (b.number == a.baby) b.label,
          if (a.place.isNotEmpty) a.place,
        ].join(' · '),
        onTap: () => context.push(Routes.appointment, extra: a),
      ),
    );
  }
}

class _Immunization extends ConsumerWidget {
  const _Immunization();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.dekapColors;
    final open =
        ref.watch(immunizationPlanProvider).where((v) => v.needsVisit).toList();
    final paused = ref.watch(selectedBabyInNicuProvider);
    final late = open.where((v) => v.status == VisitStatus.late).length;
    final next = open.where((v) => v.status != VisitStatus.late).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const LogSectionTitle('Imunisasi'),
        const BabyFilter(),
        DekapSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (paused)
                Text(immunizationPausedText,
                    style: DekapType.body.copyWith(color: c.foreground))
              else if (next != null) ...[
                VisitHeader(next),
                const SizedBox(height: DekapSpace.s2),
                Text(
                    next.missing
                        .where((d) => !d.regional)
                        .map((d) => d.label)
                        .join(', '),
                    style: DekapType.body.copyWith(color: c.foreground)),
              ] else
                Text(
                    late == 0
                        ? 'Semua imunisasi sampai usia 18 bulan sudah dicatat.'
                        : 'Tidak ada jadwal baru.',
                    style: DekapType.body.copyWith(color: c.foreground)),
              if (late > 0 && !paused) ...[
                const SizedBox(height: DekapSpace.s3),
                Text('$late jadwal sebelumnya belum lengkap dicatat.',
                    style: DekapType.bodySm.copyWith(color: c.foregroundMuted)),
              ],
              const SizedBox(height: DekapSpace.s3),
              OutlinedButton(
                onPressed: () =>
                    context.push(Routes.logKind(LogKind.immunization.name)),
                child: const Text('Lihat dan catat imunisasi'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
