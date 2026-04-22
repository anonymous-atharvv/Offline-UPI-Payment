part of 'bank_model.dart';

class BankModelAdapter extends TypeAdapter<BankModel> {
  @override final int typeId = 1;
  @override
  BankModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{for (var i = 0; i < n; i++) reader.readByte(): reader.read()};
    return BankModel(
      id: f[0] as String, name: f[1] as String, maskedAccountNo: f[2] as String,
      ifsc: f[3] as String, balance: f[4] as double? ?? 0.0,
      isPrimary: f[5] as bool? ?? false, colorValue: f[6] as int,
      bankCode: f[7] as String, isLinked: f[8] as bool? ?? true,
      lastSynced: f[9] as DateTime? ?? DateTime.now(),
    );
  }
  @override
  void write(BinaryWriter writer, BankModel obj) {
    writer.writeByte(10)
      ..writeByte(0)..write(obj.id)..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.maskedAccountNo)..writeByte(3)..write(obj.ifsc)
      ..writeByte(4)..write(obj.balance)..writeByte(5)..write(obj.isPrimary)
      ..writeByte(6)..write(obj.colorValue)..writeByte(7)..write(obj.bankCode)
      ..writeByte(8)..write(obj.isLinked)..writeByte(9)..write(obj.lastSynced);
  }
}
