import 'package:dekap/core/providers/core_providers.dart';
import 'package:dekap/core/storage/storage_exception.dart';
import 'package:dekap/features/logbook/domain/usecases/memory_logs.dart';
import 'package:dekap/features/logbook/presentation/providers/logbook_providers.dart';
import 'package:dekap/features/onboarding/domain/entities/onboarding_profile.dart';
import 'package:dekap/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:dekap/features/profile/domain/usecases/delete_memory.dart';
import 'package:dekap/features/profile/domain/usecases/end_with_loss.dart';
import 'package:dekap/features/profile/domain/usecases/switch_phase.dart';
import 'package:dekap/features/profile/domain/usecases/undo_phase_switch.dart';
import 'package:dekap/features/profile/domain/usecases/update_analytics_consent.dart';
import 'package:dekap/features/profile/domain/usecases/update_phase_data.dart';
import 'package:dekap/features/schedule/presentation/providers/schedule_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final updatePhaseDataProvider =
    Provider((ref) => UpdatePhaseData(ref.watch(onboardingRepositoryProvider)));
final switchPhaseProvider =
    Provider((ref) => SwitchPhase(ref.watch(onboardingRepositoryProvider)));
final endWithLossProvider =
    Provider((ref) => EndWithLoss(ref.watch(onboardingRepositoryProvider)));
final undoPhaseSwitchProvider =
    Provider((ref) => UndoPhaseSwitch(ref.watch(onboardingRepositoryProvider)));
final deleteMemoryProvider =
    Provider((ref) => DeleteMemory(ref.watch(onboardingRepositoryProvider)));
final updateAnalyticsConsentProvider = Provider(
    (ref) => UpdateAnalyticsConsent(ref.watch(onboardingRepositoryProvider)));

final profileActionsProvider = Provider(ProfileActions.new);

class ProfileActions {
  const ProfileActions(this._ref);

  final Ref _ref;

  OnboardingProfile get _current => _ref.read(savedProfileProvider)!;

  void _publish(OnboardingProfile profile) =>
      _ref.read(savedProfileProvider.notifier).set(profile);

  Future<void> updateData(PhaseData data) async =>
      _publish(await _ref.read(updatePhaseDataProvider)(_current, data,
          today: _ref.read(todayProvider)));

  Future<void> keepCorrectedAge(bool keep) =>
      updateData(_current.baby!.withCorrectedAfterLimit(keep));

  Future<void> setNicu(int number, NicuStatus status) {
    final baby = _current.baby!;
    return updateData(baby.withBabies([
      for (final b in baby.babies) b.number == number ? b.withNicu(status) : b,
    ]));
  }

  Future<void> switchTo(PhaseData data) async {
    _publish(await _ref.read(switchPhaseProvider)(_current, data,
        today: _ref.read(todayProvider)));
    await _stopHiddenTimers();
  }

  Future<void> endWithLoss(
      {DateTime? date, String note = '', Set<int>? babies}) async {
    _publish(await _ref.read(endWithLossProvider)(_current,
        today: _ref.read(todayProvider),
        now: _ref.read(clockProvider)(),
        date: date,
        note: note,
        babies: babies));
    await _stopHiddenTimers(closed: babies ?? const {});
  }

  Future<void> undoSwitch() async {
    _publish(await _ref.read(undoPhaseSwitchProvider)(_current,
        today: _ref.read(todayProvider)));
    await _stopHiddenTimers();
  }

  Future<void> setNursingEnded(bool ended) async {
    await updateData(_current.baby!
        .withNursingEndedAt(ended ? _ref.read(todayProvider) : null));
    await _stopHiddenTimers();
  }

  /// Catatan harian dihapus lebih dulu, jadi kalau gagal Kenangan masih ada
  /// dan penghapusan bisa diulang.
  Future<void> deleteMemory(Loss memory) async {
    final records = _current.memories
        .where((r) => r.loss!.closedAt == memory.closedAt)
        .toList();
    final logs = logsOfMemory(_ref.read(logbookProvider), records);
    await _ref
        .read(logbookProvider.notifier)
        .apply(delete: [for (final e in logs) e.id]);
    final active = _current.baby;
    final closed = {
      for (final r in records)
        if (r.data case final BabyData data)
          for (final b in data.babies)
            if (active?.babyOf(b.number) == null) b.number
    };
    if (closed.isNotEmpty) {
      await _ref.read(careTargetsProvider.notifier).remove(closed);
    }
    await _ref.read(appointmentsProvider.notifier).removeMemory(records);
    _publish(await _ref.read(deleteMemoryProvider)(_current, memory));
  }

  /// Fasenya sudah tersimpan, jadi timer yang gagal dihentikan tidak
  /// membatalkannya. Timer itu juga tidak tampil di fase baru.
  Future<void> _stopHiddenTimers({Set<int> closed = const {}}) async {
    final visible = _ref.read(visibleKindsProvider);
    final notifier = _ref.read(timersProvider.notifier);
    for (final timer in _ref.read(timersProvider).values.toList()) {
      final next = visible.contains(timer.kind) ? timer.without(closed) : null;
      if (next != null && closed.isEmpty) continue;
      try {
        await (next == null ? notifier.cancel(timer.kind) : notifier.put(next));
      } on StorageException {
        return;
      }
    }
  }

  Future<void> setAnalytics(bool allowed) async => _publish(
      await _ref.read(updateAnalyticsConsentProvider)(_current, allowed,
          at: DateTime.now().toUtc()));
}
