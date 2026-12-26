import 'dart:async';

import 'package:dekap/core/notifications/notification_gateway.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationGateway implements NotificationGateway {
  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<void>.broadcast();
  Future<void>? _ready;
  Future<void> _queue = Future.value();

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Pengingat',
      channelDescription: 'Pengingat yang kamu atur di Dekap',
      importance: Importance.high,
      priority: Priority.high,
      visibility: NotificationVisibility.private,
    ),
    iOS: DarwinNotificationDetails(),
  );

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

  Future<void> _init() async {
    try {
      await (_ready ??= _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
          iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false),
        ),
        onDidReceiveNotificationResponse: (_) => _taps.add(null),
      ));
    } catch (_) {
      _ready = null;
      rethrow;
    }
  }

  /// Berurutan, supaya pembatalan tidak disusul penjadwalan yang lebih lama.
  Future<void> _inOrder(Future<void> Function() action) {
    final next = _queue.then((_) async {
      await _init();
      await action();
    });
    _queue = next.catchError((_) {});
    return next;
  }

  @override
  Stream<void> get taps => _taps.stream;

  @override
  Future<bool> openedFromNotification() async {
    await _init();
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp ?? false;
  }

  @override
  Future<bool> isAllowed() async {
    await _init();
    if (_android case final android?) {
      return await android.areNotificationsEnabled() ?? false;
    }
    return (await _ios?.checkPermissions())?.isEnabled ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    await _init();
    if (_android case final android?) {
      return await android.requestNotificationsPermission() ?? false;
    }
    return await _ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> openSettings() async {
    await _init();
    await _plugin.openAppNotificationSettings();
  }

  /// Jamnya tidak dibuat persis karena izin alarm persis di Android khusus
  /// untuk aplikasi alarm dan kalender.
  @override
  Future<void> replaceAll(List<AppNotification> notifications) =>
      _inOrder(() async {
        await _plugin.cancelAll();
        for (final (id, n) in notifications.indexed) {
          await _plugin.zonedSchedule(
            id: id,
            title: 'Dekap',
            body: n.body,
            scheduledDate: tz.TZDateTime.from(n.at, tz.UTC),
            notificationDetails: _details,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      });

  @override
  Future<void> cancelAll() => _inOrder(_plugin.cancelAll);
}
