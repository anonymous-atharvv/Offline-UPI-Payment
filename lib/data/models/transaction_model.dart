import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 2)
class TransactionModel extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String txnId;
  @HiveField(2) final String type; // 'debit' | 'credit'
  @HiveField(3) final double amount;
  @HiveField(4) final String toVpa;
  @HiveField(5) final String fromVpa;
  @HiveField(6) final String toName;
  @HiveField(7) final String fromName;
  @HiveField(8) String status;
  @HiveField(9) final String method;
  @HiveField(10) final String note;
  @HiveField(11) final DateTime timestamp;
  @HiveField(12) DateTime? syncedAt;
  @HiveField(13) final String? offlineProofJson;
  @HiveField(14) final String? bankId;
  @HiveField(15) final String? referenceNumber;
  @HiveField(16) String? category;
  @HiveField(17) final String signature;

  TransactionModel({
    required this.id,
    required this.txnId,
    required this.type,
    required this.amount,
    required this.toVpa,
    required this.fromVpa,
    this.toName = '',
    this.fromName = '',
    required this.status,
    required this.method,
    this.note = '',
    required this.timestamp,
    this.syncedAt,
    this.offlineProofJson,
    this.bankId,
    this.referenceNumber,
    this.category,
    required this.signature,
  });

  bool get isOffline => method != 'ONLINE';
  bool get isPendingSync => status == 'PENDING_SYNC';
  bool get isSuccess => status == 'SUCCESS';
  bool get isDebit => type == 'debit';

  String get counterpartyName => isDebit ? toName : fromName;
  String get counterpartyVpa => isDebit ? toVpa : fromVpa;

  Map<String, dynamic> toJson() => {
    'id': id, 'txnId': txnId, 'type': type, 'amount': amount,
    'toVpa': toVpa, 'fromVpa': fromVpa, 'toName': toName, 'fromName': fromName,
    'status': status, 'method': method, 'note': note,
    'timestamp': timestamp.toIso8601String(),
    'syncedAt': syncedAt?.toIso8601String(),
    'offlineProofJson': offlineProofJson, 'bankId': bankId,
    'referenceNumber': referenceNumber, 'category': category,
    'signature': signature,
  };
}
