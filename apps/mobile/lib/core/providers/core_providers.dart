import 'package:dekap/core/storage/document_store.dart';
import 'package:dekap/core/storage/period_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final documentStoreProvider =
    Provider<DocumentStore>((ref) => throw UnimplementedError());

final periodStoreProvider =
    Provider<PeriodStore>((ref) => throw UnimplementedError());

final todayProvider =
    Provider<DateTime>((ref) => DateUtils.dateOnly(DateTime.now()));

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}
