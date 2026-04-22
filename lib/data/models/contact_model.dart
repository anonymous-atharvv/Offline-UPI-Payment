import 'package:hive/hive.dart';

part 'contact_model.g.dart';

@HiveType(typeId: 3)
class ContactModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) String name;
  @HiveField(2) String vpa;
  @HiveField(3) String? phone;
  @HiveField(4) bool isFavorite;
  @HiveField(5) bool isMerchant;
  @HiveField(6) final int colorValue;
  @HiveField(7) final DateTime addedAt;
  @HiveField(8) DateTime? lastTransactedAt;
  @HiveField(9) int transactionCount;
  @HiveField(10) String? notes;

  ContactModel({
    required this.id,
    required this.name,
    required this.vpa,
    this.phone,
    this.isFavorite = false,
    this.isMerchant = false,
    required this.colorValue,
    required this.addedAt,
    this.lastTransactedAt,
    this.transactionCount = 0,
    this.notes,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (name.isNotEmpty) return name[0].toUpperCase();
    return '?';
  }

  ContactModel copyWith({
    String? name, String? vpa, String? phone, bool? isFavorite,
    bool? isMerchant, DateTime? lastTransactedAt, int? transactionCount, String? notes,
  }) {
    return ContactModel(
      id: id, name: name ?? this.name, vpa: vpa ?? this.vpa,
      phone: phone ?? this.phone, isFavorite: isFavorite ?? this.isFavorite,
      isMerchant: isMerchant ?? this.isMerchant, colorValue: colorValue,
      addedAt: addedAt, lastTransactedAt: lastTransactedAt ?? this.lastTransactedAt,
      transactionCount: transactionCount ?? this.transactionCount, notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'vpa': vpa, 'phone': phone,
    'isFavorite': isFavorite, 'isMerchant': isMerchant, 'colorValue': colorValue,
    'addedAt': addedAt.toIso8601String(),
  };
}
