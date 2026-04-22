part of 'transaction_model.dart';

class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override final int typeId = 2;
  @override
  TransactionModel read(BinaryReader reader) {
    final n = reader.readByte();
    final f = <int, dynamic>{for (var i = 0; i < n; i++) reader.readByte(): reader.read()};
    return TransactionModel(
      id: f[0] as String, txnId: f[1] as String, type: f[2] as String,
      amount: f[3] as double, toVpa: f[4] as String, fromVpa: f[5] as String,
      toName: f[6] as String? ?? '', fromName: f[7] as String? ?? '',
      status: f[8] as String, method: f[9] as String, note: f[10] as String? ?? '',
      timestamp: f[11] as DateTime, syncedAt: f[12] as DateTime?,
      offlineProofJson: f[13] as String?, bankId: f[14] as String?,
      referenceNumber: f[15] as String?, category: f[16] as String?,
      signature: f[17] as String? ?? '',
    );
  }
  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeByte(18)
      ..writeByte(0)..write(obj.id)..writeByte(1)..write(obj.txnId)
      ..writeByte(2)..write(obj.type)..writeByte(3)..write(obj.amount)
      ..writeByte(4)..write(obj.toVpa)..writeByte(5)..write(obj.fromVpa)
      ..writeByte(6)..write(obj.toName)..writeByte(7)..write(obj.fromName)
      ..writeByte(8)..write(obj.status)..writeByte(9)..write(obj.method)
      ..writeByte(10)..write(obj.note)..writeByte(11)..write(obj.timestamp)
      ..writeByte(12)..write(obj.syncedAt)..writeByte(13)..write(obj.offlineProofJson)
      ..writeByte(14)..write(obj.bankId)..writeByte(15)..write(obj.referenceNumber)
      ..writeByte(16)..write(obj.category)..writeByte(17)..write(obj.signature);
  }
}
