import 'package:drift/drift.dart';

part 'app_database.g.dart';

@DataClassName('DocumentRow')
class Documents extends Table {
  TextColumn get key => text()();
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DataClassName('PeriodRow')
class Periods extends Table {
  TextColumn get startDate => text()();
  TextColumn get endDate => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {startDate};
}

@DriftDatabase(tables: [Documents, Periods])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(periods);
        },
      );
}
