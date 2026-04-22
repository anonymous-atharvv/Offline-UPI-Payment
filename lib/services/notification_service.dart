import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:logger/logger.dart';
import '../core/constants/app_constants.dart';

class NotificationService {
  static final _log = Logger();
  static FlutterLocalNotificationsPlugin? _plugin;

  static Future<void> initialize(FlutterLocalNotificationsPlugin plugin) async {
    _plugin = plugin;
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    await plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    await _createChannels(plugin);
    _log.i('Notifications initialized');
  }

  static Future<void> _createChannels(FlutterLocalNotificationsPlugin plugin) async {
    const androidPlugin = AndroidFlutterLocalNotificationsPlugin();
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.paymentChannelId,
        AppConstants.paymentChannelName,
        description: 'Payment success and failure alerts',
        importance: Importance.high,
        playSound: true,
      ),
    );
    await androidPlugin.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.syncChannelId,
        AppConstants.syncChannelName,
        description: 'Background sync alerts',
        importance: Importance.defaultImportance,
      ),
    );
  }

  static Future<void> showPaymentSuccess({required String name, required double amount}) async {
    await _plugin?.show(
      1,
      '✅ Payment Sent',
      '₹${amount.toStringAsFixed(2)} sent to $name successfully',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.paymentChannelId, AppConstants.paymentChannelName,
          importance: Importance.high, priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(presentAlert: true, presentSound: true),
      ),
    );
  }

  static Future<void> showSyncComplete(int count) async {
    await _plugin?.show(
      2,
      '🔄 Sync Complete',
      '$count offline transaction(s) synced successfully',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.syncChannelId, AppConstants.syncChannelName,
          importance: Importance.defaultImportance,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }

  static Future<void> showPaymentQueued(String txnId) async {
    await _plugin?.show(
      3,
      '📡 Offline Payment Queued',
      'Transaction $txnId queued. Will sync when internet restores.',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.syncChannelId, AppConstants.syncChannelName,
          importance: Importance.defaultImportance,
          icon: '@mipmap/ic_launcher',
        ),
      ),
    );
  }
}
