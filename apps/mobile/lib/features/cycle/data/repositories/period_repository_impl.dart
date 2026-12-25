import 'package:dekap/core/storage/app_database.dart';
import 'package:dekap/core/storage/period_store.dart';
import 'package:dekap/features/cycle/domain/entities/period.dart';
import 'package:dekap/features/cycle/domain/repositories/period_repository.dart';

class PeriodRepositoryImpl implements PeriodRepository {
  const PeriodRepositoryImpl(this._store);

  final PeriodStore _store;

  @override
  List<Period> getAll() => [
        for (final row in _store.readAll())
          Period(
            start: DateTime.parse(row.startDate),
            end: row.endDate == null ? null : DateTime.parse(row.endDate!),
          ),
      ];

  @override
  Future<void> apply(
          {List<Period> save = const [], List<DateTime> delete = const []}) =>
      _store.apply(
        save: [
          for (final p in save)
            PeriodRow(
                startDate: _iso(p.start),
                endDate: p.end == null ? null : _iso(p.end!)),
        ],
        delete: [for (final d in delete) _iso(d)],
      );

  @override
  Future<void> clear() => _store.clear();

  static String _iso(DateTime d) => d.toIso8601String().substring(0, 10);
}
