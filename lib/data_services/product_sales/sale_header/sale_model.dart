import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';
import 'package:thesilo/shared_resources.dart';

class Sale {
  final String id;
  final String companyId;
  final String locationId;
  final String invoiceNumber;
  final String customerId;
  final String customerNameSnapshot; // Names change; invoices shouldn't
  final String? customerPhoneSnapshot;
  final String? customerEmailSnapshot;
  final String customerAddressSnapshot;
  final DateTime invoiceDate;
  final DateTime dueDate;
  final String status; // 'draft', 'paid(ns)', 'paid(s)', 'overdue'
  final String currency;
  final List<SoldItem> items; // Nested items
  final Map<String, dynamic> metadata;

  Sale({
    required this.id,
    required this.companyId,
    required this.locationId,
    required this.invoiceNumber,
    required this.customerId,
    required this.customerNameSnapshot,
    required this.customerPhoneSnapshot,
    required this.customerEmailSnapshot,
    required this.customerAddressSnapshot,
    required this.invoiceDate,
    required this.dueDate,
    this.status = 'draft',
    this.currency = 'NGN',
    this.items = const [],
    this.metadata = const {},
  });

  // Calculate totals dynamically from items
  double get totalSubtotal => items.fold(0, (sum, item) => sum + item.subtotal);
  double get totalTax => items.fold(0, (sum, item) => sum + item.taxAmount);
  double get grandTotal => totalSubtotal + totalTax;

  factory Sale.empty() {
    return Sale(
      id: '',
      companyId: '',
      locationId: '',
      invoiceNumber: '',
      customerId: '',
      customerNameSnapshot: '',
      customerPhoneSnapshot: '',
      customerEmailSnapshot: '',
      customerAddressSnapshot: '',
      invoiceDate: DateTime.now(),
      dueDate: DateTime.now().add(Duration(days: 1)),
      status: 'DRAFT',
      currency: SharedResources.managerCompanySetting!.reportingCurrency,
      items: [],
      metadata: {},
    );
  }

  factory Sale.fromJson(Map<String, dynamic> json) {
      final itemsData = json['sold_items'] as List<dynamic>?;

      return Sale(
        id: json['id'] as String,
        companyId: json['company_id'] as String,
        locationId: json['location_id'] as String,
        invoiceNumber: json['invoice_number'] as String,
        customerId: json['customer_id'] as String,
        customerNameSnapshot: json['customer_name_snapshot'] as String,
        customerPhoneSnapshot: json['customer_phone_snapshot'] as String,
        customerEmailSnapshot: json['customer_email_snapshot'] as String?,
        customerAddressSnapshot: json['customer_address_snapshot'] as String,
        invoiceDate: DateTime.parse(json['invoice_date'] as String),
        dueDate: DateTime.parse(json['due_date'] as String),
        status: json['status'] as String,
        currency: json['currency'] as String,
        metadata: json['metadata'] as Map<String, dynamic>? ?? {},
        items: itemsData != null
            ? itemsData.map((i) => SoldItem.fromJson(i)).toList()
            : [],
      );
    }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'company_id': companyId,
    'location_id': locationId,
    'invoice_number': invoiceNumber,
    'customer_id': customerId,
    'customer_name_snapshot': customerNameSnapshot,
    'customer_phone_snapshot': customerPhoneSnapshot,
    'customer_email_snapshot': customerEmailSnapshot,
    'customer_address_snapshot': customerAddressSnapshot,
    'invoice_date': invoiceDate.toIso8601String(),
    'due_date': dueDate.toIso8601String(),
    'status': status,
    'currency': currency,
    'metadata': metadata,
  };

  Sale copyWith({
    String? id,
    String? companyId,
    String? locationId,
    String? invoiceNumber,
    String? customerId,
    String? customerNameSnapshot,
    String? customerPhoneSnapshot,
    String? customerEmailSnapshot,
    String? customerAddressSnapshot,
    DateTime? invoiceDate,
    DateTime? dueDate,
    String? status,
    String? currency,
    Map<String, dynamic>? metadata,
    List<SoldItem>? items,
  }) {
    return Sale(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      locationId: locationId ?? this.locationId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerId: customerId ?? this.customerId,
      customerNameSnapshot: customerNameSnapshot ?? this.customerNameSnapshot,
      customerPhoneSnapshot: customerPhoneSnapshot ?? this.customerPhoneSnapshot,
      customerEmailSnapshot: customerEmailSnapshot ?? this.customerEmailSnapshot,
      customerAddressSnapshot: customerAddressSnapshot ?? this.customerAddressSnapshot,
      invoiceDate: invoiceDate ?? this.invoiceDate,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      currency: currency ?? this.currency,
      items: items ?? this.items,
      metadata: metadata ?? this.metadata,
    );
  }
}


enum PaymentMethod {
  cash("CASH"),
  card("CARD"),
  cheque("CHEQUE"),
  online("ONLINE");

  final String value;

  const PaymentMethod(this.value);
}
