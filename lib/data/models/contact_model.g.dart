part of 'contact_model.dart';

class ContactModelAdapter extends TypeAdapter<ContactModel> {
  @override final int typeId = 3;
  @override
  ContactModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{for (var i = 0; i < n; i++) reader.readByte(): reader.read()};
    return ContactModel(
      id: f[0] as String, name: f[1] as String, vpa: f[2] as String,
      phone: f[3] as String?, isFavorite: f[4] as bool? ?? false,
      isMerchant: f[5] as bool? ?? false, colorValue: f[6] as int,
      addedAt: f[7] as DateTime? ?? DateTime.now(),
      lastTransactedAt: f[8] as DateTime?, transactionCount: f[9] as int? ?? 0,
      notes: f[10] as String?,
    );
  }
  @override
  void write(BinaryWriter writer, ContactModel obj) {
    writer.writeByte(11)
      ..writeByte(0)..write(obj.id)..writeByte(1)..write(obj.name)
      ..writeByte(2)..write(obj.vpa)..writeByte(3)..write(obj.phone)
      ..writeByte(4)..write(obj.isFavorite)..writeByte(5)..write(obj.isMerchant)
      ..writeByte(6)..write(obj.colorValue)..writeByte(7)..write(obj.addedAt)
      ..writeByte(8)..write(obj.lastTransactedAt)..writeByte(9)..write(obj.transactionCount)
      ..writeByte(10)..write(obj.notes);
  }
}
