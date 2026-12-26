import 'dart:async';

import 'package:dekap/core/notifications/notification_gateway.dart';

class FakeNotificationGateway implements NotificationGateway {
  List<AppNotification> scheduled = const [];
  bool allowed = false;
  bool grantOnRequest = true;
  bool failing = false;
  int requests = 0;
  final tapped = StreamController<void>.broadcast();

  @override
  Stream<void> get taps => tapped.stream;
  @override
  Future<bool> openedFromNotification() async => false;
  @override
  Future<bool> isAllowed() async => allowed;
  @override
  Future<bool> requestPermission() async {
    requests++;
    return allowed = grantOnRequest;
  }

  @override
  Future<void> openSettings() async {}
  @override
  Future<void> replaceAll(List<AppNotification> notifications) async {
    if (failing) throw StateError('gagal');
    scheduled = notifications;
  }

  @override
  Future<void> cancelAll() async => scheduled = const [];
}
