import 'package:hive/hive.dart';
import 'bank_model.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) String name;
  @HiveField(2) String phone;
  @HiveField(3) String vpa;
  @HiveField(4) List<BankModel> banks;
  @HiveField(5) String kycLevel;
  @HiveField(6) double dailyLimit;
  @HiveField(7) double perTxnLimit;
  @HiveField(8) double offlineLimit;
  @HiveField(9) bool isOnboarded;
  @HiveField(10) String? profileImagePath;
  @HiveField(11) DateTime createdAt;
  @HiveField(12) int pinAttempts;
  @HiveField(13) DateTime? lockoutUntil;

  UserModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.vpa,
    required this.banks,
    this.kycLevel = 'FULL',
    this.dailyLimit = 100000.0,
    this.perTxnLimit = 100000.0,
    this.offlineLimit = 2000.0,
    this.isOnboarded = false,
    this.profileImagePath,
    required this.createdAt,
    this.pinAttempts = 0,
    this.lockoutUntil,
  });

  BankModel? get primaryBank => banks.where((b) => b.isPrimary).firstOrNull ?? banks.firstOrNull;

  bool get isLockedOut {
    if (lockoutUntil == null) return false;
    return DateTime.now().isBefore(lockoutUntil!);
  }

  UserModel copyWith({
    String? name, String? phone, String? vpa, List<BankModel>? banks,
    String? kycLevel, double? dailyLimit, double? perTxnLimit,
    double? offlineLimit, bool? isOnboarded, String? profileImagePath,
    int? pinAttempts, DateTime? lockoutUntil,
  }) {
    return UserModel(
      id: id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      vpa: vpa ?? this.vpa,
      banks: banks ?? this.banks,
      kycLevel: kycLevel ?? this.kycLevel,
      dailyLimit: dailyLimit ?? this.dailyLimit,
      perTxnLimit: perTxnLimit ?? this.perTxnLimit,
      offlineLimit: offlineLimit ?? this.offlineLimit,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      createdAt: createdAt,
      pinAttempts: pinAttempts ?? this.pinAttempts,
      lockoutUntil: lockoutUntil ?? this.lockoutUntil,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'phone': phone, 'vpa': vpa,
    'kycLevel': kycLevel, 'dailyLimit': dailyLimit,
    'perTxnLimit': perTxnLimit, 'offlineLimit': offlineLimit,
    'isOnboarded': isOnboarded,
    'banks': banks.map((b) => b.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
  };
}
