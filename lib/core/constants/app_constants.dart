class AppConstants {
  AppConstants._();

  // App
  static const String appName = 'PayZap';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  static const String bundleId = 'com.payzap.app';

  // UPI
  static const String upiScheme = 'upi://pay';
  static const String defaultCurrency = 'INR';
  static const double offlineTxnLimit = 2000.0;   // RBI compliant ₹2000 offline
  static const double perTxnLimit = 100000.0;
  static const double dailyLimit = 100000.0;
  static const int pinLength = 6;
  static const int maxPinAttempts = 3;
  static const int pinLockoutMinutes = 30;

  // USSD
  static const String ussdBase = '*99*1*3*';
  static const String ussdSuffix = '#';
  static const String nationalUSSD = '*99#';

  // Hive Boxes
  static const String userBox = 'user_box';
  static const String transactionBox = 'transaction_box';
  static const String contactBox = 'contact_box';
  static const String syncQueueBox = 'sync_queue_box';
  static const String settingsBox = 'settings_box';

  // Secure Storage Keys
  static const String pinKey = 'upi_pin_hash';
  static const String saltKey = 'pin_salt';
  static const String encryptionKeyKey = 'vault_encryption_key';
  static const String biometricEnabledKey = 'biometric_enabled';
  static const String deviceIdKey = 'device_id';

  // Network
  static const int connectTimeoutMs = 10000;
  static const int receiveTimeoutMs = 15000;
  static const String baseUrl = 'https://api.payzap.in/v1';

  // Offline Methods
  static const String methodUSSD = 'USSD';
  static const String methodSMS = 'SMS_FALLBACK';
  static const String methodNFC = 'NFC_P2P';
  static const String methodBLE = 'BLE';
  static const String methodOnline = 'ONLINE';
  static const String methodStoredCred = 'STORED_CREDENTIAL';

  // Transaction Status
  static const String statusSuccess = 'SUCCESS';
  static const String statusPending = 'PENDING';
  static const String statusPendingSync = 'PENDING_SYNC';
  static const String statusFailed = 'FAILED';

  // Background Sync
  static const String syncTaskName = 'payzap_sync_task';
  static const int syncIntervalMinutes = 15;

  // Analytics
  static const String categoryFood = 'Food & Dining';
  static const String categoryTransport = 'Transport';
  static const String categoryShopping = 'Shopping';
  static const String categoryBills = 'Bills & Recharge';
  static const String categoryOthers = 'Others';

  // NFC
  static const String nfcTagType = 'NDEF';
  static const String nfcPayloadType = 'payzap/payment';

  // Notification Channels
  static const String syncChannelId = 'sync_channel';
  static const String syncChannelName = 'Sync Notifications';
  static const String paymentChannelId = 'payment_channel';
  static const String paymentChannelName = 'Payment Notifications';

  // Error Messages
  static const String errNetworkUnavailable = 'No internet connection. Using offline mode.';
  static const String errInvalidPin = 'Incorrect PIN. Please try again.';
  static const String errLimitExceeded = 'Amount exceeds transaction limit.';
  static const String errOfflineLimitExceeded = 'Amount exceeds offline limit of ₹2,000.';
  static const String errInvalidVPA = 'Invalid UPI ID format.';
  static const String errInsufficientBalance = 'Insufficient balance.';

  // Regex
  static const String vpaRegex = r'^[a-zA-Z0-9._-]+@[a-zA-Z]{2,}$';
  static const String phoneRegex = r'^[6-9]\d{9}$';
  static const String amountRegex = r'^\d+(\.\d{1,2})?$';
}
