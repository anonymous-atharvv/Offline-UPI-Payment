import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:logger/logger.dart';

import '../constants/app_constants.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/user_model.dart';
import '../../data/models/contact_model.dart';
import '../../data/models/bank_model.dart';

class HiveStorage {
  HiveStorage._();
  static final _log = Logger();

  static Future<void> initialize() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      await Hive.initFlutter(dir.path);

      // Register Adapters
      if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(UserModelAdapter());
      if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(BankModelAdapter());
      if (!Hive.isAdapterRegistered(2)) Hive.registerAdapter(TransactionModelAdapter());
      if (!Hive.isAdapterRegistered(3)) Hive.registerAdapter(ContactModelAdapter());

      // Open Boxes
      await Hive.openBox<UserModel>(AppConstants.userBox);
      await Hive.openBox<TransactionModel>(AppConstants.transactionBox);
      await Hive.openBox<ContactModel>(AppConstants.contactBox);
      await Hive.openBox(AppConstants.syncQueueBox);
      await Hive.openBox(AppConstants.settingsBox);

      _log.i('Hive storage initialized successfully');
    } catch (e) {
      _log.e('Hive initialization failed', error: e);
      rethrow;
    }
  }

  static Box<UserModel> get userBox => Hive.box<UserModel>(AppConstants.userBox);
  static Box<TransactionModel> get transactionBox => Hive.box<TransactionModel>(AppConstants.transactionBox);
  static Box<ContactModel> get contactBox => Hive.box<ContactModel>(AppConstants.contactBox);
  static Box get syncQueue => Hive.box(AppConstants.syncQueueBox);
  static Box get settings => Hive.box(AppConstants.settingsBox);

  // Generic helpers
  static Future<void> putSetting(String key, dynamic value) async {
    await settings.put(key, value);
  }

  static T? getSetting<T>(String key, {T? defaultValue}) {
    return settings.get(key, defaultValue: defaultValue) as T?;
  }

  static Future<void> clearAllBoxes() async {
    await userBox.clear();
    await transactionBox.clear();
    await contactBox.clear();
    await syncQueue.clear();
    await settings.clear();
  }
}
