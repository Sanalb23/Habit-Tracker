/// Low-level abstraction over the underlying local notification package
/// (`flutter_local_notifications` + `timezone`).
///
/// Keeping package-specific types behind this interface allows the
/// `NotificationRepository` implementation to be tested cleanly with mocks and
/// decouples business logic from plugin upgrades.
abstract interface class LocalNotificationDataSource {
  Future<void> initialize();

  Future<bool> requestPermissions();

  Future<void> openNotificationSettings();

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required bool repeatWeekly,
    required String channelId,
    required String channelName,
    required String channelDescription,
    String? payload,
  });

  Future<void> cancel(int id);

  Future<void> cancelAll();
}
