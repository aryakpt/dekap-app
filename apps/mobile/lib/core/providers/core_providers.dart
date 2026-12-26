import 'package:dekap/core/notifications/notification_gateway.dart';
import 'package:dekap/core/share/pdf_sharer.dart';
import 'package:dekap/core/storage/document_store.dart';
import 'package:dekap/core/storage/log_store.dart';
import 'package:dekap/core/storage/period_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

final documentStoreProvider =
    Provider<DocumentStore>((ref) => throw UnimplementedError());

final periodStoreProvider =
    Provider<PeriodStore>((ref) => throw UnimplementedError());

final logStoreProvider =
    Provider<LogStore>((ref) => throw UnimplementedError());

final eraseAllDataProvider =
    Provider<Future<void> Function()>((ref) => throw UnimplementedError());

final notificationGatewayProvider =
    Provider<NotificationGateway>((ref) => const NoNotifications());

final pdfSharerProvider = Provider<PdfSharer>((ref) => const NoPdfSharer());

final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final todayProvider =
    Provider<DateTime>((ref) => DateUtils.dateOnly(DateTime.now()));

final openDialerProvider = Provider<Future<bool> Function(String number)>(
    (ref) => (number) => launchUrl(Uri(scheme: 'tel', path: number)));

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void set(ThemeMode mode) => state = mode;
}
