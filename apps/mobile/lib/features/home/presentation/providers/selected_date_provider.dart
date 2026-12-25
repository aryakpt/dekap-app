import 'package:dekap/core/providers/core_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedDateProvider =
    NotifierProvider.autoDispose<SelectedDateNotifier, DateTime>(
        SelectedDateNotifier.new);

class SelectedDateNotifier extends AutoDisposeNotifier<DateTime> {
  @override
  DateTime build() => ref.watch(todayProvider);

  void select(DateTime date) => state = DateUtils.dateOnly(date);

  void backToToday() => state = ref.read(todayProvider);
}
