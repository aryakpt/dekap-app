import 'dart:math';

import 'package:dekap/core/clinical/clinical_dates.dart';
import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/features/logbook/data/repositories/logbook_repository_impl.dart';
import 'package:dekap/features/logbook/domain/entities/active_timer.dart';
import 'package:dekap/features/logbook/domain/entities/care_targets.dart';
import 'package:dekap/features/logbook/domain/entities/log_entry.dart';
import 'package:dekap/features/logbook/domain/repositories/logbook_repository.dart';
import 'package:dekap/features/logbook/domain/usecases/care_attention.dart';
import 'package:dekap/features/logbook/domain/usecases/memory_logs.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final logbookRepositoryProvider = Provider<LogbookRepository>((ref) =>
    LogbookRepositoryImpl(
        ref.watch(logStoreProvider), ref.watch(documentStoreProvider)));

String newLogId(LogKind kind) => newId(kind.name);

String newId(String prefix) {
  final random = Random.secure();
  final suffix = [
    for (var i = 0; i < 8; i++)
      random.nextInt(256).toRadixString(16).padLeft(2, '0')
  ].join();
  return '$prefix-$suffix';
}

final logbookProvider =
    NotifierProvider<LogbookNotifier, List<LogEntry>>(LogbookNotifier.new);

class LogbookNotifier extends Notifier<List<LogEntry>> {
  LogbookRepository get _repository => ref.read(logbookRepositoryProvider);

  @override
  List<LogEntry> build() => ref.watch(logbookRepositoryProvider).getEntries();

  Future<void> apply(
      {List<LogEntry> save = const [], List<String> delete = const []}) async {
    await _repository.apply(save: save, delete: delete);
    state = _repository.getEntries();
  }

  Future<void> clear() async {
    await _repository.clear();
    state = const [];
    ref
      ..invalidate(timersProvider)
      ..invalidate(careTargetsProvider)
      ..invalidate(checklistProvider)
      ..invalidate(selectedBabyProvider);
  }
}

final babiesProvider = Provider<List<Baby>>((ref) =>
    ref.watch(savedProfileProvider)?.baby?.babies ?? const [Baby(number: 1)]);

final babyBirthDateProvider = Provider<DateTime?>(
    (ref) => ref.watch(savedProfileProvider)?.baby?.birthDate);

final selectedBabyInNicuProvider = Provider<bool>((ref) {
  final selected = ref.watch(selectedBabyProvider);
  return ref.watch(babiesProvider).any((b) => b.number == selected && b.inNicu);
});

final selectedBabyProvider =
    NotifierProvider<SelectedBabyNotifier, int>(SelectedBabyNotifier.new);

class SelectedBabyNotifier extends Notifier<int> {
  @override
  int build() {
    ref.watch(babiesProvider
        .select((babies) => babies.map((b) => b.number).join(',')));
    return ref.read(babiesProvider).first.number;
  }

  void select(int baby) => state = baby;
}

/// Catatan milik kehamilan atau bayi yang aktif saja, terbaru lebih dulu.
final activeLogsProvider = Provider<List<LogEntry>>((ref) {
  final profile = ref.watch(savedProfileProvider);
  final data = profile?.data;
  final memories = [...?profile?.memories];
  final entries = ref.watch(logbookProvider);
  final since = switch (data) {
    PregnancyData(:final earliestStart) => earliestStart,
    BabyData(:final birthDate) => birthDate,
    RecoveryData(:final startedAt) => startedAt,
    _ => null,
  };
  return [
    for (final e in entries)
      if (e.kind.phases.contains(data?.phase) &&
          (since == null || !e.at.isBefore(since)) &&
          (e.baby == null ||
              data is! BabyData ||
              data.babyOf(e.baby!) != null) &&
          !memories.any((r) => belongsToRecord(e, r)))
        e
  ];
});

final visibleKindsProvider = Provider<Set<LogKind>>((ref) => visibleKinds(
    ref.watch(savedProfileProvider)?.data,
    hasStoredMilk:
        ref.watch(activeLogsProvider).any((e) => e is MilkBag && e.isStored)));

final kindLogsProvider = Provider.family<List<LogEntry>, LogKind>((ref, kind) =>
    _logsOf(
        ref.watch(activeLogsProvider), kind, ref.watch(selectedBabyProvider)));

List<LogEntry> _logsOf(List<LogEntry> logs, LogKind kind, int baby) => [
      for (final e in logs)
        if (e.kind == kind && (e.baby == null || e.baby == baby)) e
    ];

/// Semua bayi diperiksa, bukan hanya yang sedang dipilih.
final stoolAttentionProvider = Provider<List<Baby>>((ref) {
  final logs = ref.watch(activeLogsProvider);
  final birthDate = ref.watch(babyBirthDateProvider);
  return [
    for (final baby in ref.watch(babiesProvider))
      if (worryingStool(_logsOf(logs, LogKind.diaper, baby.number).cast(),
              birthDate: birthDate) !=
          null)
        baby
  ];
});

final babyWeightProvider = Provider.family<int?, int>((ref, baby) {
  for (final e in ref.watch(activeLogsProvider)) {
    if (e is GrowthMeasurement &&
        (e.baby == null || e.baby == baby) &&
        e.weightGram != null) {
      return e.weightGram;
    }
  }
  return ref.watch(savedProfileProvider)?.baby?.babyOf(baby)?.weightGram;
});

final latestWeightProvider = Provider<int?>(
    (ref) => ref.watch(babyWeightProvider(ref.watch(selectedBabyProvider))));

final gestationalWeeksProvider = Provider<int?>((ref) {
  final lmp = ref.watch(savedProfileProvider)?.pregnancy?.lmp;
  return lmp == null
      ? null
      : gestationalAge(lmp, today: ref.watch(todayProvider)).weeks;
});

final timersProvider =
    NotifierProvider<TimersNotifier, Map<LogKind, ActiveTimer>>(
        TimersNotifier.new);

class TimersNotifier extends Notifier<Map<LogKind, ActiveTimer>> {
  LogbookRepository get _repository => ref.read(logbookRepositoryProvider);

  @override
  Map<LogKind, ActiveTimer> build() =>
      ref.watch(logbookRepositoryProvider).getTimers();

  Future<void> put(ActiveTimer timer) => _save({...state, timer.kind: timer});

  Future<void> cancel(LogKind kind) => _save({...state}..remove(kind));

  /// ID sesi berasal dari jam mulai, jadi mengulang setelah gagal tidak
  /// membuat catatan ganda.
  Future<void> finish(LogKind kind, List<LogEntry> entries) async {
    await ref.read(logbookProvider.notifier).apply(save: entries);
    await cancel(kind);
  }

  /// State berubah lebih dulu supaya ketukan cepat tidak ada yang hilang.
  Future<void> _save(Map<LogKind, ActiveTimer> next) async {
    final before = state;
    state = next;
    try {
      await _repository.saveTimers(next);
    } catch (_) {
      if (identical(state, next)) state = before;
      rethrow;
    }
  }
}

final careTargetsProvider =
    NotifierProvider<CareTargetsNotifier, Map<int, CareTargets>>(
        CareTargetsNotifier.new);

class CareTargetsNotifier extends Notifier<Map<int, CareTargets>> {
  @override
  Map<int, CareTargets> build() =>
      ref.watch(logbookRepositoryProvider).getTargets();

  Future<void> set(int baby, CareTargets targets) async {
    await _save({...state, baby: targets});
  }

  Future<void> remove(Set<int> babies) => _save({
        for (final MapEntry(:key, :value) in state.entries)
          if (!babies.contains(key)) key: value
      });

  Future<void> _save(Map<int, CareTargets> next) async {
    await ref.read(logbookRepositoryProvider).saveTargets(next);
    state = next;
  }
}

final babyTargetsProvider = Provider<CareTargets>((ref) =>
    ref.watch(careTargetsProvider)[ref.watch(selectedBabyProvider)] ??
    const CareTargets());

final checklistProvider =
    NotifierProvider<ChecklistNotifier, Set<String>>(ChecklistNotifier.new);

class ChecklistNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => ref.watch(logbookRepositoryProvider).getChecklist();

  Future<void> toggle(String item, bool done) async {
    final next = {...state};
    done ? next.add(item) : next.remove(item);
    await ref.read(logbookRepositoryProvider).saveChecklist(next);
    state = next;
  }
}
