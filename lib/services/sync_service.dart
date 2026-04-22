import 'package:workmanager/workmanager.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:logger/logger.dart';
import '../core/constants/app_constants.dart';
import 'payment_service.dart';
import 'notification_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((taskName, inputData) async {
    if (taskName == AppConstants.syncTaskName) {
      final connectivity = await Connectivity().checkConnectivity();
      if (!connectivity.contains(ConnectivityResult.none)) {
        final synced = await PaymentService.syncPendingTransactions();
        if (synced > 0) await NotificationService.showSyncComplete(synced);
      }
    }
    return true;
  });
}

class SyncService {
  static final _log = Logger();

  static Future<void> initialize() async {
    await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    await _registerPeriodicSync();

    // Listen for connectivity changes
    Connectivity().onConnectivityChanged.listen((results) {
      if (!results.contains(ConnectivityResult.none)) {
        _syncNow();
      }
    });
    _log.i('SyncService initialized');
  }

  static Future<void> _registerPeriodicSync() async {
    await Workmanager().registerPeriodicTask(
      AppConstants.syncTaskName,
      AppConstants.syncTaskName,
      frequency: const Duration(minutes: AppConstants.syncIntervalMinutes),
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.keep,
    );
  }

  static Future<void> _syncNow() async {
    final synced = await PaymentService.syncPendingTransactions();
    if (synced > 0) {
      await NotificationService.showSyncComplete(synced);
      _log.i('Foreground sync: $synced transactions');
    }
  }

  static Future<void> triggerManualSync() => _syncNow();
}
