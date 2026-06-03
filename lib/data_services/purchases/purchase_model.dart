import 'package:thesilo/data_services/purchases/purchased_items.dart';

enum POStatus {
  pending('PENDING'),
  finalized('FINALIZED'),
  cancelled('CANCELLED');

  const POStatus(this.value);

  final String value;
}

class PurchaseOrder {
  final String id;
  final String companyId;
  final String orderNumber;
  final String? invoiceNumber;
  final String supplierId;
  final POStatus status;
  final DateTime orderedAt;
  final DateTime? receivedAt;
  final String targetLocationId;
  final String? notes;
  final List<PurchaseOrderItem> items;

  PurchaseOrder({
    required this.id,
    required this.companyId,
    required this.orderNumber,
    this.invoiceNumber,
    required this.supplierId,
    this.status = POStatus.pending,
    required this.orderedAt,
    this.receivedAt,
    required this.targetLocationId,
    this.notes,
    required this.items,
  });

  // Calculate totals across all items
  double get grandExpectedTotal =>
      items.fold(0.0, (sum, item) => sum + item.expectedTotal);
  double get grandActualTotal =>
      items.fold(0.0, (sum, item) => sum + item.actualTotal);

  factory PurchaseOrder.empty() => PurchaseOrder(
    id: '',
    companyId: '',
    invoiceNumber: '',
    notes: '',
    receivedAt: null,
    orderNumber: '',
    supplierId: '',
    status: POStatus.pending,
    orderedAt: DateTime.now(),
    targetLocationId: '',
    items: [],
  );

  PurchaseOrder copyWith({
    String? id,
    String? companyId,
    String? orderNumber,
    String? invoiceNumber,
    String? supplierId,
    POStatus? status,
    DateTime? orderedAt,
    DateTime? receivedAt,
    String? notes,
    String? targetLocationId,
    List<PurchaseOrderItem>? items,
  }) => PurchaseOrder(
    id: id ?? this.id,
    companyId: companyId ?? this.companyId,
    orderNumber: orderNumber ?? this.orderNumber,
    invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    supplierId: supplierId ?? this.supplierId,
    status: status ?? this.status,
    orderedAt: orderedAt ?? this.orderedAt,
    receivedAt: receivedAt ?? this.receivedAt,
    notes: notes ?? this.notes,
    targetLocationId: targetLocationId ?? this.targetLocationId,
    items: items ?? this.items,
  );

  factory PurchaseOrder.fromJson(Map<String, dynamic> json) {
    var itemsList = (json['po_items'] as List? ?? [])
        .map((i) => PurchaseOrderItem.fromJson(i))
        .toList();

    return PurchaseOrder(
      id: json['id'],
      companyId: json['company_id'],
      orderNumber: json['order_number'],
      invoiceNumber: json['invoice_number'],
      supplierId: json['supplier_id'],
      status: POStatus.values.byName(json['status'].toString().toLowerCase()),
      orderedAt: DateTime.parse(json['ordered_at']),
      receivedAt: json['received_at'] != null
          ? DateTime.parse(json['received_at'])
          : null,
      notes: json['notes'],
      targetLocationId: json['target_location_id'],
      items: itemsList,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'company_id': companyId,
    'order_number': orderNumber,
    'invoice_number': invoiceNumber,
    'supplier_id': supplierId,
    'status': status.value.toUpperCase(),
    'ordered_at': orderedAt.toIso8601String(),
    'received_at': receivedAt?.toIso8601String(),
    'notes': notes,
    'target_location_id': targetLocationId,
    'items': items.map((item) => item.toJson()).toList(),
  };
}


class FinalizedPurchaseOrder {
  final String id;
  final String companyId;
  final String orderNumber;
  final String invoiceNumber;
  final String supplierId;
  final POStatus status;
  final DateTime orderedAt;
  final DateTime receivedAt;
  final String targetLocationId;
  final String? notes;
  final List<PurchaseOrderItem> items;

  FinalizedPurchaseOrder({
    required this.id,
    required this.companyId,
    required this.orderNumber,
    required this.invoiceNumber,
    required this.supplierId,
    this.status = POStatus.pending,
    required this.orderedAt,
    required this.receivedAt,
    required this.targetLocationId,
    this.notes,
    required this.items,
  });

  // Calculate totals across all items
  double get grandExpectedTotal =>
      items.fold(0.0, (sum, item) => sum + item.expectedTotal);
  double get grandActualTotal =>
      items.fold(0.0, (sum, item) => sum + item.actualTotal);

  factory FinalizedPurchaseOrder.empty() => FinalizedPurchaseOrder(
    id: '',
    companyId: '',
    invoiceNumber: '',
    notes: '',
    receivedAt: DateTime.now(),
    orderNumber: '',
    supplierId: '',
    status: POStatus.finalized,
    orderedAt: DateTime.now(),
    targetLocationId: '',
    items: [],
  );

  FinalizedPurchaseOrder copyWith({
    String? id,
    String? companyId,
    String? orderNumber,
    String? invoiceNumber,
    String? supplierId,
    POStatus? status,
    DateTime? orderedAt,
    DateTime? receivedAt,
    String? notes,
    String? targetLocationId,
    List<PurchaseOrderItem>? items,
  }) => FinalizedPurchaseOrder(
    id: id ?? this.id,
    companyId: companyId ?? this.companyId,
    orderNumber: orderNumber ?? this.orderNumber,
    invoiceNumber: invoiceNumber ?? this.invoiceNumber,
    supplierId: supplierId ?? this.supplierId,
    status: status ?? this.status,
    orderedAt: orderedAt ?? this.orderedAt,
    receivedAt: receivedAt ?? this.receivedAt,
    notes: notes ?? this.notes,
    targetLocationId: targetLocationId ?? this.targetLocationId,
    items: items ?? this.items,
  );

  factory FinalizedPurchaseOrder.fromJson(Map<String, dynamic> json) {
    var itemsList = (json['po_items'] as List? ?? [])
        .map((i) => PurchaseOrderItem.fromJson(i))
        .toList();

    return FinalizedPurchaseOrder(
      id: json['id'],
      companyId: json['company_id'],
      orderNumber: json['order_number'],
      invoiceNumber: json['invoice_number'],
      supplierId: json['supplier_id'],
      status: POStatus.values.byName(json['status'].toString().toLowerCase()),
      orderedAt: DateTime.parse(json['ordered_at']),
      receivedAt: DateTime.parse(json['received_at']),
      notes: json['notes'],
      targetLocationId: json['target_location_id'],
      items: itemsList,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'company_id': companyId,
    'order_number': orderNumber,
    'invoice_number': invoiceNumber,
    'supplier_id': supplierId,
    'status': status.value.toUpperCase(),
    'ordered_at': orderedAt.toIso8601String(),
    'received_at': receivedAt.toIso8601String(),
    'notes': notes,
    'target_location_id': targetLocationId,
    'items': items.map((item) => item.toJson()).toList(),
  };
}
