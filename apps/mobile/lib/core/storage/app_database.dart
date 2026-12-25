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

@DataClassName('LogRow')
class Logs extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();
  TextColumn get at => text()();
  TextColumn get body => text()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(tables: [Documents, Periods, Logs])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 3;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) await m.createTable(periods);
          if (from < 3) await m.createTable(logs);
        },
      );
}
