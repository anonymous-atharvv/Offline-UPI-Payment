// GENERATED CODE - Hive TypeAdapter
// Run: flutter pub run build_runner build

part of 'user_model.dart';

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numFields = reader.readByte();
    final fields = <int, dynamic>{for (var i = 0; i < numFields; i++) reader.readByte(): reader.read()};
    return UserModel(
      id: fields[0] as String, name: fields[1] as String,
      phone: fields[2] as String, vpa: fields[3] as String,
      banks: (fields[4] as List).cast<BankModel>(),
      kycLevel: fields[5] as String? ?? 'FULL',
      dailyLimit: fields[6] as double? ?? 100000.0,
      perTxnLimit: fields[7] as double? ?? 100000.0,
      offlineLimit: fields[8] as double? ?? 2000.0,
      isOnboarded: fields[9] as bool? ?? false,
      profileImagePath: fields[10] as String?,
      createdAt: fields[11] as DateTime? ?? DateTime.now(),
      pinAttempts: fields[12] as int? ?? 0,
      lockoutUntil: fields[13] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer.writeByte(14)
      ..writeByte(0)..write(obj.id)..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.phone)..writeByte(3)..write(obj.vpa)
      ..writeByte(4)..write(obj.banks)..writeByte(5)..write(obj.kycLevel)
      ..writeByte(6)..write(obj.dailyLimit)..writeByte(7)..write(obj.perTxnLimit)
      ..writeByte(8)..write(obj.offlineLimit)..writeByte(9)..write(obj.isOnboarded)
      ..writeByte(10)..write(obj.profileImagePath)..writeByte(11)..write(obj.createdAt)
      ..writeByte(12)..write(obj.pinAttempts)..writeByte(13)..write(obj.lockoutUntil);
  }
}
