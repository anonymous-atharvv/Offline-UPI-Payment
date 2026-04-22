import 'package:hive/hive.dart';

part 'bank_model.g.dart';

@HiveType(typeId: 1)
class BankModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String name;
  @HiveField(2) final String maskedAccountNo;
  @HiveField(3) final String ifsc;
  @HiveField(4) double balance;
  @HiveField(5) bool isPrimary;
  @HiveField(6) final int colorValue;
  @HiveField(7) final String bankCode;
  @HiveField(8) bool isLinked;
  @HiveField(9) DateTime lastSynced;

  BankModel({
    required this.id,
    required this.name,
    required this.maskedAccountNo,
    required this.ifsc,
    this.balance = 0.0,
    this.isPrimary = false,
    required this.colorValue,
    required this.bankCode,
    this.isLinked = true,
    required this.lastSynced,
  });

  BankModel copyWith({double? balance, bool? isPrimary, bool? isLinked, DateTime? lastSynced}) {
    return BankModel(
      id: id, name: name, maskedAccountNo: maskedAccountNo,
      ifsc: ifsc, balance: balance ?? this.balance,
      isPrimary: isPrimary ?? this.isPrimary,
      colorValue: colorValue, bankCode: bankCode,
      isLinked: isLinked ?? this.isLinked,
      lastSynced: lastSynced ?? this.lastSynced,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'maskedAccountNo': maskedAccountNo,
    'ifsc': ifsc, 'balance': balance, 'isPrimary': isPrimary,
    'colorValue': colorValue, 'bankCode': bankCode,
  };
}
