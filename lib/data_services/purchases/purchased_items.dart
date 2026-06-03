class PurchaseOrderItem {
  final String id;
  final String companyId;
  final String headerId;
  final String productId;
  final double qtyOrdered;
  final double qtyReceived;
  final double unitCostAtOrder;
  final double unitCostAtReceipt;
  final double? inputTax;

  PurchaseOrderItem({
    required this.id,
    required this.companyId,
    required this.headerId,
    required this.productId,
    required this.qtyOrdered,
    this.qtyReceived = 0,
    required this.unitCostAtOrder,
    this.unitCostAtReceipt = 0,
    this.inputTax = 0,
  });

  // Financial Helpers
  double get expectedTotal => unitCostAtOrder * qtyOrdered;
  double get actualTotal => unitCostAtReceipt * qtyReceived;
  bool get hasDiscrepancy => qtyOrdered != qtyReceived;

  factory PurchaseOrderItem.empty() => PurchaseOrderItem(
    id: '',
    companyId: '',
    headerId: '',
    productId: '',
    qtyOrdered: 1,
    qtyReceived: 0,
    unitCostAtOrder: 0,
    unitCostAtReceipt: 0,
    inputTax: 0,
  );

  PurchaseOrderItem copyWith({
    String? id,
    String? headerId,
    String? companyId,
    String? productId,
    double? qtyOrdered,
    double? qtyReceived,
    double? unitCostAtOrder,
    double? unitCostAtReceipt,
    double? inputTax,
  }) => PurchaseOrderItem(
    id: id ?? this.id,
    headerId: headerId ?? this.headerId,
    companyId: companyId ?? this.companyId,
    productId: productId ?? this.productId,
    qtyOrdered: qtyOrdered ?? this.qtyOrdered,
    qtyReceived: qtyReceived ?? this.qtyReceived,
    unitCostAtOrder: unitCostAtOrder ?? this.unitCostAtOrder,
    unitCostAtReceipt: unitCostAtReceipt ?? this.unitCostAtReceipt,
    inputTax: inputTax ?? this.inputTax,
  );

  factory PurchaseOrderItem.fromJson(Map<String, dynamic> json) =>
      PurchaseOrderItem(
        id: json['id'],
        headerId: json['header_id'],
        companyId: json['company_id'],
        productId: json['product_id'],
        qtyOrdered: json['qty_ordered'] ?? 0,
        qtyReceived: json['qty_received'] ?? 0,
        unitCostAtOrder: double.parse(json['unit_cost_at_order'].toString()),
        unitCostAtReceipt: double.parse(
          json['unit_cost_at_receipt'].toString(),
        ),
        inputTax: double.parse(json['input_tax'].toString()),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'header_id': headerId,
    'company_id': companyId,
    'product_id': productId,
    'qty_ordered': qtyOrdered,
    'qty_received': qtyReceived,
    'unit_cost_at_order': unitCostAtOrder.toString(),
    'unit_cost_at_receipt': unitCostAtReceipt.toString(),
    'input_tax': inputTax.toString(),
  };
}
