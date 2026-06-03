import 'package:thesilo/data_services/transfers/transferred_item.dart';

class StockTransfer {
  final String id;
  final String companyId;
  final String transferNumber;
  final String fromBranchId;
  final String toBranchId;
  final String senderId;
  final String receiverId;
  final List<TransferredItem> items;
  final DateTime completedAt;

  StockTransfer({
    required this.id,
    required this.companyId,
    required this.transferNumber,
    required this.fromBranchId,
    required this.toBranchId,
    required this.senderId,
    required this.receiverId,
    required this.items,
    required this.completedAt,
  });

  factory StockTransfer.fromJson(Map<String, dynamic> json) => StockTransfer(
    id: json['id'] as String,
    companyId: json['company_id'] as String,
    transferNumber: json['transfer_number'] as String,
    fromBranchId: json['from_branch'] as String,
    toBranchId: json['to_branch'] as String,
    senderId: json['sender_id'] as String,
    receiverId: json['receiver_id'] as String,
    items: (json['items'] as List)
        .map((i) => TransferredItem.fromJson(i))
        .toList(),
    completedAt: DateTime.parse(json['completed_at'] as String),
  );

  // Note: We don't usually need a 'new' factory here because
  // StockTransfers are created by the DB RPC from a PendingTransfer.
}
