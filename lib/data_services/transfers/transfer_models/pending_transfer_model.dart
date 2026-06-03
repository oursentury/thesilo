import 'package:thesilo/data_services/transfers/transferred_item.dart';
import 'package:uuid/uuid.dart';

class PendingTransfer {
  final String id;
  final String companyId;
  final String transferNumber;
  final String fromBranchId;
  final String toBranchId;
  final String senderId;
  final List<TransferredItem> items;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;

  PendingTransfer({
    required this.id,
    required this.companyId,
    required this.transferNumber,
    required this.fromBranchId,
    required this.toBranchId,
    required this.senderId,
    required this.items,
    required this.metadata,
    required this.createdAt,
  });

  factory PendingTransfer.empty() {
    return PendingTransfer(
      id: '',
      companyId: '',
      transferNumber: '',
      fromBranchId: '',
      toBranchId: '',
      senderId: '',
      items: [],
      metadata: {},
      createdAt: DateTime.now(),
    );
  }

  factory PendingTransfer.fromJson(Map<String, dynamic> json) =>
      PendingTransfer(
        id: json['id'] as String,
        companyId: json['company_id'] as String,
        transferNumber: json['transfer_number'] as String,
        fromBranchId: json['from_branch'] as String,
        toBranchId: json['to_branch'] as String,
        senderId: json['sender_id'] as String,
        items: (json['items'] as List)
            .map((i) => TransferredItem.fromJson(i))
            .toList(),
        metadata: json['metadata'] as Map<String, dynamic>,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
    'id': id.isEmpty ? Uuid().v4() : id,
    'company_id': companyId,
    'transfer_number': transferNumber,
    'from_branch': fromBranchId,
    'to_branch': toBranchId,
    'sender_id': senderId,
    'items': items.map((e) => e.toJson()).toList(),
    'metadata': metadata,
    'created_at': createdAt.toIso8601String(),
  };

  PendingTransfer copyWith({
    String? id,
    String? companyId,
    String? transferNumber,
    String? fromBranchId,
    String? toBranchId,
    String? senderId,
    List<TransferredItem>? items,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
  }) => PendingTransfer(
    id: id ?? Uuid().v4(),
    companyId: companyId ?? this.companyId,
    transferNumber: transferNumber ?? this.transferNumber,
    fromBranchId: fromBranchId ?? this.fromBranchId,
    toBranchId: toBranchId ?? this.toBranchId,
    senderId: senderId ?? this.senderId,
    items: items ?? this.items,
    metadata: metadata ?? this.metadata,
    createdAt: createdAt ?? this.createdAt,
  );
}
