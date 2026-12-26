class AppNotification {
  const AppNotification({required this.at, required this.body});

  final DateTime at;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is AppNotification && other.at == at && other.body == body;

  @override
  int get hashCode => Object.hash(at, body);
}

abstract interface class NotificationGateway {
  /// Ketukan notifikasi saat aplikasi sudah terbuka.
  Stream<void> get taps;

  Future<bool> openedFromNotification();

  Future<bool> isAllowed();

  Future<bool> requestPermission();

  Future<void> openSettings();

  Future<void> replaceAll(List<AppNotification> notifications);

  Future<void> cancelAll();
}

class NoNotifications implements NotificationGateway {
  const NoNotifications();

  @override
  Stream<void> get taps => const Stream.empty();
  @override
  Future<bool> openedFromNotification() async => false;
  @override
  Future<bool> isAllowed() async => true;
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<void> openSettings() async {}
  @override
  Future<void> replaceAll(List<AppNotification> notifications) async {}
  @override
  Future<void> cancelAll() async {}
}
