import 'package:equatable/equatable.dart';
import 'package:thesilo/shared_resources.dart';

class CompanySetting extends Equatable {
  final String id;
  final String companyId;
  final String invoiceNote;
  final List<String>? dba; // Doing Business As
  final String companyPlan;
  final DateTime renewalDate;
  final DateTime lastRenewal;
  final double taxRate;
  final String? logoUrl;
  final String? website;
  final String taxReturnsFrequency; // e.g., 'MONTHLY', 'QUARTERLY'
  final String accountingMethod; // e.g., 'CASH', 'ACCRUAL'
  final String fiscalYear; // e.g., '2026'
  final int firstMonthOfFiscalYear; // 1 for Jan, 10 for Oct, etc.
  final String reportingCurrency;
  final String inventoryMethod; // 'FIFO', 'AVERAGE', 'LIFO'

  const CompanySetting({
    required this.id,
    required this.companyId,
    required this.invoiceNote,
    this.dba,
    required this.companyPlan,
    required this.renewalDate,
    required this.lastRenewal,
    required this.taxRate,
    this.logoUrl,
    this.website,
    required this.taxReturnsFrequency,
    required this.accountingMethod,
    required this.fiscalYear,
    required this.firstMonthOfFiscalYear,
    required this.reportingCurrency,
    required this.inventoryMethod,
  });

  factory CompanySetting.empty() {
    return CompanySetting(
      id: '',
      companyId: '',
      invoiceNote: '',
      dba: [],
      companyPlan: SubscriptionPlan.free.value,
      renewalDate: DateTime.now(),
      lastRenewal: DateTime.now(),
      taxRate: 0.0,
      taxReturnsFrequency: 'ANNUAL',
      accountingMethod: 'CASH',
      fiscalYear: DateTime.now().year.toString(),
      firstMonthOfFiscalYear: 1,
      reportingCurrency: 'USD',
      inventoryMethod: 'FIFO',
    );
  }

  @override
  List<Object?> get props => [
        id,
        companyId,
        invoiceNote,
        dba,
        companyPlan,
        renewalDate,
        lastRenewal,
        taxRate,
        taxReturnsFrequency,
        accountingMethod,
        fiscalYear,
        firstMonthOfFiscalYear,
        reportingCurrency,
        inventoryMethod,
      ];

  factory CompanySetting.fromJson(Map<String, dynamic> json) {
    return CompanySetting(
      id: json['id']?.toString() ?? '',
      companyId: json['company_id']?.toString() ?? '',
      invoiceNote: json['invoice_note']?.toString() ?? '',
      // Use .map and .toList() for safer array casting
      dba: json['dba'] != null
          ? (json['dba'] as List).map((e) => e.toString()).toList()
          : null,
      companyPlan: json['company_plan']?.toString() ?? 'FREE',
      // Safe Date Parsing
      renewalDate: json['renewal_date'] != null
          ? DateTime.parse(json['renewal_date'])
          : DateTime.now(),
      lastRenewal: json['last_renewal'] != null
          ? DateTime.parse(json['last_renewal'])
          : DateTime.now(),
      taxRate: (json['tax_rate'] as num?)?.toDouble() ?? 0.0,
      logoUrl: json['logo_url'],
      website: json['website'],
      taxReturnsFrequency: json['tax_returns_frequency']?.toString() ?? 'ANNUAL',
      accountingMethod: json['accounting_method']?.toString() ?? 'CASH',
      fiscalYear: json['fiscal_year']?.toString() ?? DateTime.now().year.toString(),
      firstMonthOfFiscalYear: json['first_month_of_fiscal_year'] as int? ?? 1,
      reportingCurrency: json['reporting_currency']?.toString() ?? 'USD',
      inventoryMethod: json['inventory_method']?.toString() ?? 'FIFO',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id.isNotEmpty) 'id': id,
      'company_id': companyId,
      'invoice_note': invoiceNote,
      'dba': dba,
      'company_plan': companyPlan,
      'renewal_date': renewalDate.toIso8601String(),
      'last_renewal': lastRenewal.toIso8601String(),
      'tax_rate': taxRate,
      'logo_url': logoUrl,
      'website': website,
      'tax_returns_frequency': taxReturnsFrequency,
      'accounting_method': accountingMethod,
      'fiscal_year': fiscalYear,
      'first_month_of_fiscal_year': firstMonthOfFiscalYear,
      'reporting_currency': reportingCurrency,
      'inventory_method': inventoryMethod,
    };
  }

  CompanySetting copyWith({
    String? id,
    String? companyId,
    String? invoiceNote,
    List<String>? dba,
    String? companyPlan,
    DateTime? renewalDate,
    DateTime? lastRenewal,
    double? taxRate,
    String? logoUrl,
    String? website,
    String? taxReturnsFrequency,
    String? accountingMethod,
    String? fiscalYear,
    int? firstMonthOfFiscalYear,
    String? reportingCurrency,
    String? inventoryMethod,
  }) {
    return CompanySetting(
      id: id ?? this.id,
      companyId: companyId ?? this.companyId,
      invoiceNote: invoiceNote ?? this.invoiceNote,
      dba: dba ?? this.dba,
      companyPlan: companyPlan ?? this.companyPlan,
      renewalDate: renewalDate ?? this.renewalDate,
      lastRenewal: lastRenewal ?? this.lastRenewal,
      taxRate: taxRate ?? this.taxRate,
      logoUrl: logoUrl ?? this.logoUrl,
      website: website ?? this.website,
      taxReturnsFrequency: taxReturnsFrequency ?? this.taxReturnsFrequency,
      accountingMethod: accountingMethod ?? this.accountingMethod,
      fiscalYear: fiscalYear ?? this.fiscalYear,
      firstMonthOfFiscalYear: firstMonthOfFiscalYear ?? this.firstMonthOfFiscalYear,
      reportingCurrency: reportingCurrency ?? this.reportingCurrency,
      inventoryMethod: inventoryMethod ?? this.inventoryMethod,
    );
  }
}
