import 'package:dekap/features/cycle/domain/entities/period.dart';

abstract interface class PeriodRepository {
  List<Period> getAll();

  Future<void> apply(
      {List<Period> save = const [], List<DateTime> delete = const []});

  Future<void> clear();
}
