import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:printing/printing.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/customers/persistent_forms/add_customer.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/printout/draft_notifier.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/printout/invoice_print.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/sales_invoices/persistent_forms/add_items.dart';
import 'package:thesilo/data_services/customers/customer_model.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';
import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/shared_notifiers.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

class GenerateInvoice extends ConsumerStatefulWidget {
  const GenerateInvoice({super.key});

  @override
  ConsumerState<GenerateInvoice> createState() => _GenerateInvoiceState();
}

class _GenerateInvoiceState extends ConsumerState<GenerateInvoice> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<InvoiceType> _invoiceTypeController =
      FSelectController();
  final FSelectController<InvoiceClass> _invoiceStatusController =
      FSelectController();
  final FDateFieldController _invoiceDateController = FDateFieldController(
    date: DateTime.now().toUtc(),
    validator: (value) {
      if (value == null) {
        return 'Invoice date is required';
      }
      return null;
    },
  );
  late final FDateFieldController _invoiceDueDateController = FDateFieldController(
    validator: (value) {
      final sDate = _invoiceDateController.value == null;
      if (value == null || (sDate == true ? false : value.isBefore(_invoiceDateController.value!.add(const Duration(hours: 24))))) {
        return 'Due date must be atleast 24hrs from now';
      }
      return null;
    },
  );
  final FSelectController<Customer> _customerNameController =
      FSelectController();
  final FSelectController<Customer> _customerEmailController =
      FSelectController();
  final FSelectController<Customer> _customerPhoneController =
      FSelectController();
  final FSelectController<Customer> _customerAddressController =
      FSelectController();
  final TextEditingController _salesPersonelController =
      TextEditingController();
  final TextEditingController _salesNoteController = TextEditingController();
  final FSelectController<PaymentMethod> _paymentMethodController =
      FSelectController();
  Map<String, String>? _saleMetadata = {
    'sales_attendant': '',
    'additional_notes': '',
    'payment_method': '',
  };
  final String _saleId = Uuid().v4();
  Sale saleTracer = Sale.empty();
  final String _customerId = Uuid().v4();
  bool _isGenerating = false;

  @override
  void initState() {
    _salesNoteController.addListener(() {
      if (_salesNoteController.text.isNotEmpty) {
        setState(() {
          saleTracer = saleTracer.copyWith(
            metadata: {
              ...saleTracer.metadata,
              'additional_notes': _salesNoteController.text,
            },
          );
          ref.read(invoiceDraftProvider.notifier).updateDraft(saleTracer, []);
        });
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerEmailController.dispose();
    _customerPhoneController.dispose();
    _customerAddressController.dispose();
    _salesNoteController.dispose();
    _salesPersonelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    final customersAsync = ref.watch(SharedResources.customerNotifierProvider);
    final inventoryAsync = ref.watch(SharedResources.inventoryNotifierProvider);
    final companySettingsAsync = ref.watch(
      SharedResources.companySettingsNotifierProvider,
    );
    final invoiceDraft = ref.watch(invoiceDraftProvider);

    return companySettingsAsync.when(
      error: (error, stack) =>
          Center(child: Text('Company Settings Retrieval Error: $error')),
      loading: () => const LockedThread(),
      data: (settings) {
        if (settings == null) {
          return const Center(child: Text('No company settings found'));
        }
        if (_salesNoteController.text.isEmpty &&
            settings.invoiceNote.isNotEmpty) {
          _salesNoteController.text = settings.invoiceNote;
        }
        return productsAsync.when(
          loading: () => const LockedThread(),
          error: (error, stackTrace) => Center(child: Text(error.toString())),
          data: (products) {
            return customersAsync.when(
              error: (error, stack) =>
                  Center(child: Text('Customer retrieval Error: $error')),
              loading: () => const LockedThread(),
              data: (customers) {
                return inventoryAsync.when(
                  error: (error, stack) =>
                      Center(child: Text('Inventory retrieval Error: $error')),
                  loading: () => const LockedThread(),
                  data: (inventory) {
                    final previewPdf = pw.Document();
                    final printOutPdf = pw.Document();
                    previewPdf.addPage(
                      pw.Page(
                        pageFormat: PdfPageFormat.a4,
                        margin: const pw.EdgeInsets.all(32),
                        build: (context) => buildInvoiceBody(
                          context,
                          'CUSTOMER COPY',
                          products,
                          invoiceDraft.draft,
                        ),
                      ),
                    );
                    return Form(
                      key: _formKey,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 18,
                        ),
                        color: context.theme.colors.background,
                        alignment: Alignment.center,
                        child: Column(
                          spacing: 30,
                          children: [
                            Row(
                              children: [
                                const SizedBox(width: 10),
                                FBreadcrumb(
                                  children: [
                                    FBreadcrumbItem(
                                      onPress: null,
                                      child: const Text('The Silo'),
                                    ),
                                    FBreadcrumbItem(
                                      onPress: null,
                                      child: Text(
                                        SharedResources.managerLocation!.name,
                                      ),
                                    ),
                                    FBreadcrumbItem(
                                      onPress: null,
                                      child: const Text('Product Sales'),
                                    ),
                                    FBreadcrumbItem(
                                      current: true,
                                      onPress: null,
                                      child: Text(
                                        'Generate Invoice',
                                        style: context.theme.typography.sm
                                            .copyWith(
                                              color: context.theme
                                                  .extension<Accent>()
                                                  .color,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const Expanded(child: SizedBox()),
                                FButton.icon(
                                  onPress: () {
                                    setState(() {
                                      ref.invalidate(
                                        SharedResources.salesNotifierProvider,
                                      );
                                      invoiceDraft.clearDraft();
                                    });
                                    context.pop();
                                  },
                                  child: Icon(
                                    FIcons.arrowLeft,
                                    color: context.theme.colors.destructive,
                                  ),
                                ),
                              ],
                            ),
                            Expanded(
                              child: Row(
                                spacing: 10,
                                children: [
                                  Expanded(
                                    child: Padding(
                                      padding: EdgeInsetsGeometry.only(
                                        bottom: 20,
                                      ),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: context.theme.colors.border,
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(7),
                                          ),
                                        ),
                                        child: Center(
                                          child: SizedBox(
                                            width:
                                                MediaQuery.of(
                                                  context,
                                                ).size.width *
                                                0.35,
                                            height:
                                                MediaQuery.of(
                                                  context,
                                                ).size.height *
                                                0.9,
                                            child: PdfPreview(
                                              padding: EdgeInsets.all(0),
                                              build: (format) async {
                                                final pdf = pw.Document();
                                                pdf.addPage(
                                                  pw.Page(
                                                    pageFormat:
                                                        PdfPageFormat.a4,
                                                    margin:
                                                        const pw.EdgeInsets.all(
                                                          32,
                                                        ),
                                                    build:
                                                        (
                                                          pw.Context context,
                                                        ) => buildInvoiceBody(
                                                          context,
                                                          'CUSTOMER COPY',
                                                          products,
                                                          invoiceDraft.draft,
                                                        ),
                                                  ),
                                                );
                                                return pdf.save();
                                              },
                                              allowPrinting: false,
                                              allowSharing: false,
                                              canChangePageFormat: false,
                                              canChangeOrientation: false,
                                              canDebug: false,
                                              initialPageFormat:
                                                  PdfPageFormat.a4,
                                              pdfFileName:
                                                  "invoice_${DateTime.now().millisecondsSinceEpoch}.pdf",
                                              loadingWidget: const Center(
                                                child: SizedBox(
                                                  width: 30,
                                                  child: FProgress(),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    alignment: Alignment.center,
                                    height: double.infinity,
                                    width: 658,
                                    child: Stack(
                                      alignment: Alignment.bottomCenter,
                                      children: [
                                        SingleChildScrollView(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            spacing: 24,
                                            children: [
                                              SizedBox(
                                                width: 400,
                                                child: FSelect<InvoiceType>.rich(
                                                  control: FSelectControl.managed(
                                                    controller:
                                                        _invoiceTypeController,
                                                    onChange: (value) {
                                                      if (value != null) {
                                                        setState(() {
                                                          saleTracer = saleTracer
                                                              .copyWith(
                                                                invoiceNumber:
                                                                    Miscellaneous.generateInvoiceNumber(
                                                                      value,
                                                                    ),
                                                              );
                                                          ref
                                                              .read(
                                                                invoiceDraftProvider
                                                                    .notifier,
                                                              )
                                                              .updateDraft(
                                                                saleTracer,
                                                                [],
                                                              );
                                                        });
                                                      }
                                                    },
                                                  ),
                                                  label: Text('Invoice Type'),
                                                  validator: (value) {
                                                    if (_invoiceTypeController
                                                            .value ==
                                                        null) {
                                                      return 'Please select invoice type';
                                                    }
                                                    return null;
                                                  },
                                                  format: (s) => s.label,
                                                  children: [
                                                    for (final type in [
                                                      InvoiceType.wholesale,
                                                      InvoiceType.retail,
                                                    ])
                                                      FSelectItem(
                                                        title: Text(type.label),
                                                        value: type,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FDateField.calendar(
                                                  control: FDateFieldControl.managed(
                                                    controller:
                                                        _invoiceDateController,
                                                    onChange: (value) {
                                                      setState(() {
                                                        if (value != null) {
                                                          saleTracer =
                                                              saleTracer
                                                                  .copyWith(
                                                                    invoiceDate:
                                                                        value,
                                                                  );
                                                          ref
                                                              .read(
                                                                invoiceDraftProvider
                                                                    .notifier,
                                                              )
                                                              .updateDraft(
                                                                saleTracer,
                                                                [],
                                                              );
                                                        }
                                                      });
                                                    },
                                                  ),
                                                  label: const Text('Invoice Date'),
                                                  description: const Text(
                                                    'The date when the invoice is issued.',
                                                  ),
                                                  autovalidateMode:
                                                      AutovalidateMode
                                                          .onUnfocus,
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FDateField.calendar(
                                                  start: DateTime.now(),
                                                  control: FDateFieldControl.managed(
                                                    controller:
                                                        _invoiceDueDateController,
                                                    onChange: (value) {
                                                      setState(() {
                                                        if (value != null) {
                                                          saleTracer =
                                                              saleTracer
                                                                  .copyWith(
                                                                    dueDate:
                                                                        value,
                                                                  );
                                                          ref
                                                              .read(
                                                                invoiceDraftProvider
                                                                    .notifier,
                                                              )
                                                              .updateDraft(
                                                                saleTracer,
                                                                [],
                                                              );
                                                        }
                                                      });
                                                    },
                                                  ),
                                                  label: const Text('Due Date'),
                                                  description: const Text(
                                                    'The date when the invoice is due.',
                                                  ),
                                                  autovalidateMode:
                                                      AutovalidateMode
                                                          .onUnfocus,
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FSelect<InvoiceClass>.rich(
                                                  control: FSelectControl.managed(
                                                    controller:
                                                        _invoiceStatusController,
                                                    onChange: (value) {
                                                      if (value != null) {
                                                        setState(() {
                                                          saleTracer = saleTracer
                                                              .copyWith(
                                                                status:
                                                                    value.label,
                                                              );
                                                          ref
                                                              .read(
                                                                invoiceDraftProvider
                                                                    .notifier,
                                                              )
                                                              .updateDraft(
                                                                saleTracer,
                                                                [],
                                                              );
                                                        });
                                                      }
                                                    },
                                                  ),
                                                  label: Text('Invoice Status'),
                                                  validator: (value) {
                                                    if (_invoiceStatusController
                                                            .value ==
                                                        null) {
                                                      return 'Please select invoice status';
                                                    }
                                                    return null;
                                                  },
                                                  format: (s) => s.label,
                                                  children: [
                                                    for (final type in [
                                                      InvoiceClass.proforma,
                                                      InvoiceClass
                                                          .suppliedOnCredit,
                                                      InvoiceClass.paidSupplied,
                                                      SharedResources
                                                                  .managerCompany!
                                                                  .slug ==
                                                              'kevin-festus-international-ltd'
                                                          ? null
                                                          : InvoiceClass
                                                                .paidNotSupplied,
                                                    ])
                                                      if (type != null)
                                                        FSelectItem(
                                                          title: Text(
                                                            type.label,
                                                          ),
                                                          value: type,
                                                        ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FSelect<PaymentMethod>.rich(
                                                  control: FSelectControl.managed(
                                                    controller:
                                                        _paymentMethodController,
                                                    onChange: (value) {
                                                      if (value != null) {
                                                        setState(() {
                                                          saleTracer = saleTracer
                                                              .copyWith(
                                                                metadata: {
                                                                  ...saleTracer
                                                                      .metadata,
                                                                  'payment_method':
                                                                      value
                                                                          .value,
                                                                },
                                                              );
                                                          ref
                                                              .read(
                                                                invoiceDraftProvider
                                                                    .notifier,
                                                              )
                                                              .updateDraft(
                                                                saleTracer,
                                                                [],
                                                              );
                                                        });
                                                      }
                                                    },
                                                  ),
                                                  label: Text('Payment Method'),
                                                  description: Text(
                                                    '"Online" may include but is not restricted to mobile transfers',
                                                  ),
                                                  validator: (value) {
                                                    if (_paymentMethodController
                                                            .value ==
                                                        null) {
                                                      return 'Please select payment method';
                                                    }
                                                    return null;
                                                  },
                                                  format: (s) => s.value,
                                                  children: [
                                                    for (final method in [
                                                      PaymentMethod.cash,
                                                      PaymentMethod.card,
                                                      PaymentMethod.cheque,
                                                      PaymentMethod.online,
                                                    ])
                                                      FSelectItem(
                                                        title: Text(
                                                          method.value,
                                                        ),
                                                        value: method,
                                                      ),
                                                  ],
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FTextFormField(
                                                  control:
                                                      FTextFieldControl.managed(
                                                        controller:
                                                            _salesPersonelController,
                                                      ),
                                                  label: Text(
                                                    'Sales Attendant',
                                                  ),
                                                  hint: 'e.g Joseph Liam',
                                                  description: Text(
                                                    'The staff that attended to the customer',
                                                  ),
                                                  validator: (value) {
                                                    if (value == null ||
                                                        value.isEmpty) {
                                                      return 'This field is required';
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FTextFormField.multiline(
                                                  control: FTextFieldControl.managed(
                                                    controller:
                                                        _salesNoteController,
                                                    onChange: (value) {
                                                      if (value
                                                          .text
                                                          .isNotEmpty) {
                                                        setState(() {
                                                          saleTracer = saleTracer
                                                              .copyWith(
                                                                metadata: {
                                                                  ...saleTracer
                                                                      .metadata,
                                                                  'additional_notes':
                                                                      value
                                                                          .text,
                                                                },
                                                              );
                                                          ref
                                                              .read(
                                                                invoiceDraftProvider
                                                                    .notifier,
                                                              )
                                                              .updateDraft(
                                                                saleTracer,
                                                                [],
                                                              );
                                                        });
                                                      }
                                                    },
                                                  ),
                                                  hint:
                                                      'Any additional notes...',
                                                  label: Text('Invoice Notes'),
                                                  enabled: false,
                                                  description: Text(
                                                    'Will be displayed below the invoice and may include any conditions that are mandatory',
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FDivider(),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FSelect.search(
                                                  control: FSelectControl.managed(
                                                    controller:
                                                        _customerNameController,
                                                    onChange: (value) {
                                                      setState(() {
                                                        if (value != null) {
                                                          // Update the controllers for the other fields automatically
                                                          _customerEmailController
                                                                  .value =
                                                              value;
                                                          _customerPhoneController
                                                                  .value =
                                                              value;
                                                          _customerAddressController
                                                                  .value =
                                                              value;

                                                          // Update the Sale Model
                                                          saleTracer = saleTracer.copyWith(
                                                            customerNameSnapshot:
                                                                value.name,
                                                            customerEmailSnapshot:
                                                                value.email,
                                                            customerPhoneSnapshot:
                                                                value.phone,
                                                            customerAddressSnapshot:
                                                                value.address,
                                                          );
                                                        } else {
                                                          // Handle the "Clear" case
                                                          saleTracer = saleTracer.copyWith(
                                                            customerNameSnapshot:
                                                                null,
                                                            customerEmailSnapshot:
                                                                null,
                                                            customerPhoneSnapshot:
                                                                null,
                                                            customerAddressSnapshot:
                                                                null,
                                                          );
                                                        }

                                                        // One single update to the provider
                                                        ref
                                                            .read(
                                                              invoiceDraftProvider
                                                                  .notifier,
                                                            )
                                                            .updateDraft(
                                                              saleTracer,
                                                              [],
                                                            );
                                                      });
                                                    },
                                                  ),
                                                  label: Text(
                                                    'Customer Information [Smart-Pull]',
                                                  ),
                                                  items: {
                                                    for (final customer in customers)
                                                      '${customer.name} (Phone: ${customer.phone ?? "N/A"})': customer,
                                                  },
                                                  filter: (s) {
                                                    return s.isEmpty
                                                        ? customers
                                                        : customers.where((c) {
                                                            return c.name
                                                                .toLowerCase()
                                                                .contains(
                                                                  s.toLowerCase(),
                                                                );
                                                          });
                                                  },
                                                  hint: 'e.g. John Doe',
                                                  validator: (value) {
                                                    if (value == null ||
                                                        value.name.isEmpty) {
                                                      return 'Customer name is required';
                                                    }
                                                    if (saleTracer
                                                                .customerNameSnapshot ==
                                                            "" ||
                                                        (saleTracer.customerEmailSnapshot ==
                                                                null &&
                                                            saleTracer
                                                                    .customerPhoneSnapshot ==
                                                                null) ||
                                                        saleTracer
                                                                .customerAddressSnapshot ==
                                                            "") {
                                                      return 'This customer\'s information is incomplete';
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FButton(
                                                  variant: .outline,
                                                  onPress: () => showFSheet(
                                                    side: FLayout.rtl,
                                                    context: context,
                                                    builder: (context) {
                                                      return AddCustomerSheet(
                                                        side: FLayout.rtl,
                                                      );
                                                    },
                                                  ),
                                                  child: Text(
                                                    'Add New Customer',
                                                    style: context
                                                        .theme
                                                        .typography
                                                        .sm
                                                        .copyWith(
                                                          color: context
                                                              .theme
                                                              .colors
                                                              .primary,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FDivider(),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FButton(
                                                  variant: .outline,
                                                  onPress: () => showFSheet(
                                                    side: FLayout.rtl,
                                                    context: context,
                                                    builder: (context) {
                                                      return AddItemsSheet(
                                                        inventoryItems:
                                                            inventory,
                                                        side: FLayout.rtl,
                                                        products: products,
                                                        sale: invoiceDraft
                                                            .draft
                                                            .sale,
                                                        draftNotifier:
                                                            invoiceDraft,
                                                      );
                                                    },
                                                  ),
                                                  child: Text(
                                                    'Add Sold Item',
                                                    style: context
                                                        .theme
                                                        .typography
                                                        .sm
                                                        .copyWith(
                                                          color: context
                                                              .theme
                                                              .colors
                                                              .primary,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 400,
                                                child: FButton(
                                                  variant:
                                                      FButtonVariant.outline,
                                                  onPress: () async {
                                                    if (invoiceDraft
                                                        .draft
                                                        .soldItems
                                                        .isEmpty) {
                                                      if (context.mounted) {
                                                        showFToast(
                                                          context: context,
                                                          title: const Text(
                                                            'Invalid Action',
                                                          ),
                                                          description: const Text(
                                                            'There is no sold item to remove',
                                                          ),
                                                        );
                                                      }
                                                      return;
                                                    }

                                                    // Create FRESH controller for this dialog only
                                                    final removeController =
                                                        FSelectController<
                                                          SoldItem
                                                        >();

                                                    await showFDialog(
                                                      useRootNavigator: true,
                                                      context: context,
                                                      builder: (context, style, animation) => FDialog(
                                                        constraints:
                                                            const BoxConstraints(
                                                              maxWidth: 400,
                                                            ),
                                                        animation: animation,
                                                        direction:
                                                            Axis.horizontal,
                                                        actions: [
                                                          FButton(
                                                            variant:
                                                                FButtonVariant
                                                                    .outline,
                                                            child: const Text(
                                                              'Cancel',
                                                            ),
                                                            onPress: () =>
                                                                Navigator.of(
                                                                  context,
                                                                ).pop(),
                                                          ),
                                                          FButton(
                                                            variant:
                                                                FButtonVariant
                                                                    .outline,
                                                            child: Text(
                                                              'Remove Item',
                                                              style: context
                                                                  .theme
                                                                  .typography
                                                                  .sm
                                                                  .copyWith(
                                                                    color: context
                                                                        .theme
                                                                        .colors
                                                                        .destructive,
                                                                  ),
                                                            ),
                                                            onPress: () {
                                                              final selected =
                                                                  removeController
                                                                      .value;
                                                              if (selected ==
                                                                  null) {
                                                                if (context
                                                                    .mounted) {
                                                                  showFToast(
                                                                    context:
                                                                        context,
                                                                    title: const Text(
                                                                      'No Selection',
                                                                    ),
                                                                    description:
                                                                        const Text(
                                                                          'Please select an item to remove',
                                                                        ),
                                                                  );
                                                                }
                                                                return;
                                                              }
                                                              // Remove using your InvoiceDraftNotifier pattern
                                                              final updatedSoldItems = [
                                                                ...invoiceDraft
                                                                    .draft
                                                                    .soldItems,
                                                              ];
                                                              updatedSoldItems
                                                                  .removeWhere(
                                                                    (item) =>
                                                                        item.id ==
                                                                        selected
                                                                            .id,
                                                                  );
                                                              ref
                                                                  .read(
                                                                    invoiceDraftProvider
                                                                        .notifier,
                                                                  )
                                                                  .updateDraft(
                                                                    invoiceDraft
                                                                        .draft
                                                                        .sale,
                                                                    updatedSoldItems,
                                                                  );
                                                              Navigator.of(
                                                                context,
                                                              ).pop();
                                                            },
                                                          ),
                                                        ],
                                                        title: Column(
                                                          children: [
                                                            Text(
                                                              'Remove Invoice Item',
                                                              style: context
                                                                  .theme
                                                                  .typography
                                                                  .sm
                                                                  .copyWith(
                                                                    color: context
                                                                        .theme
                                                                        .colors
                                                                        .destructive,
                                                                  ),
                                                            ),
                                                            const SizedBox(
                                                              height: 7,
                                                            ),
                                                          ],
                                                        ),
                                                        body: SizedBox(
                                                          width: 400,
                                                          child: FSelect<SoldItem>.search(
                                                            clearable: true,
                                                            hint: 'Select item',
                                                            control:
                                                                FSelectControl.managed(
                                                                  controller:
                                                                      removeController,
                                                                ),
                                                            items: {
                                                              for (var item
                                                                  in invoiceDraft
                                                                      .draft
                                                                      .soldItems)
                                                                products
                                                                        .firstWhere(
                                                                          (
                                                                            product,
                                                                          ) =>
                                                                              product.id ==
                                                                              item.productId,
                                                                          orElse: () =>
                                                                              Product.empty(),
                                                                        )
                                                                        .skuBase:
                                                                    item,
                                                            },
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: Text(
                                                    'Remove Sold Item',
                                                    style: context
                                                        .theme
                                                        .typography
                                                        .sm
                                                        .copyWith(
                                                          color: context
                                                              .theme
                                                              .colors
                                                              .destructive,
                                                        ),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(height: 110),
                                            ],
                                          ),
                                        ),
                                        Container(
                                          color:
                                              context.theme.colors.background,
                                          width: 400,
                                          height: 100,
                                          child: Row(
                                            spacing: 10,
                                            mainAxisAlignment:
                                                MainAxisAlignment.end,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              FButton(
                                                variant: .outline,
                                                onPress: () {
                                                  setState(() {
                                                    ref.invalidate(
                                                      SharedResources
                                                          .salesNotifierProvider,
                                                    );
                                                    invoiceDraft.clearDraft();
                                                  });
                                                  context.pop();
                                                },
                                                child: Text('Cancel'),
                                              ),
                                              FButton(
                                                onPress: _isGenerating
                                                    ? null
                                                    : () async {
                                                        if (!_formKey
                                                                .currentState!
                                                                .validate() ||
                                                            invoiceDraft
                                                                    .draft
                                                                    .soldItems ==
                                                                [] ||
                                                            invoiceDraft
                                                                .draft
                                                                .soldItems
                                                                .isEmpty) {
                                                          if (context.mounted) {
                                                            showFToast(
                                                              context: context,
                                                              title: Text(
                                                                'Incomplete Invoice',
                                                              ),
                                                              description: Text(
                                                                'Some vital information is missing',
                                                              ),
                                                            );
                                                          }
                                                          return;
                                                        }
                                                        if (_formKey.currentState!
                                                                    .validate() &&
                                                                invoiceDraft
                                                                        .draft
                                                                        .sale
                                                                        .status ==
                                                                    InvoiceClass
                                                                        .proforma
                                                                        .label ||
                                                            _formKey.currentState!
                                                                    .validate() &&
                                                                invoiceDraft
                                                                        .draft
                                                                        .sale
                                                                        .status ==
                                                                    InvoiceClass
                                                                        .paidNotSupplied
                                                                        .label) {
                                                          printOutPdf.addPage(
                                                            pw.Page(
                                                              pageFormat:
                                                                  PdfPageFormat
                                                                      .a4
                                                                      .landscape,
                                                              margin:
                                                                  const pw.EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        20,
                                                                    vertical:
                                                                        32,
                                                                  ),
                                                              build: (context) {
                                                                return pw.Row(
                                                                  children: [
                                                                    pw.Expanded(
                                                                      child: buildInvoiceBody(
                                                                        context,
                                                                        'CUSTOMER COPY',
                                                                        products,
                                                                        invoiceDraft
                                                                            .draft,
                                                                      ),
                                                                    ),
                                                                    pw.Container(
                                                                      margin: const pw.EdgeInsets.symmetric(
                                                                        horizontal:
                                                                            10,
                                                                      ),
                                                                      height: double
                                                                          .infinity,
                                                                      child: pw.VerticalDivider(
                                                                        color: PdfColor.fromInt(
                                                                          0xFF2D2A6E,
                                                                        ),
                                                                        thickness:
                                                                            1,
                                                                        borderStyle: pw
                                                                            .BorderStyle
                                                                            .dashed,
                                                                      ),
                                                                    ),
                                                                    pw.Expanded(
                                                                      child: buildInvoiceBody(
                                                                        context,
                                                                        'MERCHANT COPY',
                                                                        products,
                                                                        invoiceDraft
                                                                            .draft,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                );
                                                              },
                                                            ),
                                                          );
                                                          await Printing.layoutPdf(
                                                            onLayout:
                                                                (format) =>
                                                                    printOutPdf
                                                                        .save(),
                                                          );
                                                          if (context.mounted) {
                                                            context.pop();
                                                          }
                                                          return;
                                                        }
                                                        if ((_formKey
                                                                    .currentState!
                                                                    .validate() &&
                                                                invoiceDraft
                                                                        .draft
                                                                        .sale
                                                                        .status !=
                                                                    InvoiceClass
                                                                        .proforma
                                                                        .label) ||
                                                            invoiceDraft
                                                                    .draft
                                                                    .soldItems ==
                                                                [] ||
                                                            invoiceDraft
                                                                .draft
                                                                .soldItems
                                                                .isEmpty) {
                                                          setState(
                                                            () =>
                                                                _isGenerating =
                                                                    true,
                                                          );
                                                          ref
                                                                  .read(
                                                                    SharedResources
                                                                        .threadActivityProvider
                                                                        .notifier,
                                                                  )
                                                                  .state =
                                                              true;
                                                          try {
                                                            _saleMetadata = {
                                                              'sales_attendant':
                                                                  _salesPersonelController
                                                                      .text
                                                                      .toUpperCase(),
                                                            };
                                                            final newSaleInvoice = Sale(
                                                              id: _saleId,
                                                              companyId:
                                                                  SharedResources
                                                                      .managerCompany!
                                                                      .id,
                                                              locationId:
                                                                  SharedResources
                                                                      .managerLocation!
                                                                      .id,
                                                              metadata:
                                                                  _saleMetadata!,
                                                              invoiceNumber:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .invoiceNumber,
                                                              invoiceDate:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .invoiceDate,
                                                              currency:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .currency,
                                                              dueDate:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .dueDate,
                                                              status:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .status,
                                                              customerNameSnapshot:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .customerNameSnapshot
                                                                      .toUpperCase(),
                                                              customerEmailSnapshot:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .customerEmailSnapshot,
                                                              customerPhoneSnapshot:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .customerPhoneSnapshot,
                                                              customerAddressSnapshot:
                                                                  invoiceDraft
                                                                      .draft
                                                                      .sale
                                                                      .customerAddressSnapshot
                                                                      .toUpperCase(),
                                                              items: invoiceDraft
                                                                  .draft
                                                                  .soldItems,
                                                              customerId:
                                                                  _customerId,
                                                            );
                                                            if (newSaleInvoice
                                                                        .items ==
                                                                    [] ||
                                                                newSaleInvoice
                                                                    .items
                                                                    .isEmpty) {
                                                              return;
                                                            }
                                                            await ref
                                                                .read(
                                                                  SharedResources
                                                                      .salesRepositoryProvider,
                                                                )
                                                                .createSale(
                                                                  newSaleInvoice,
                                                                );
                                                            CacheInvalidationService.setUserActive(
                                                              true,
                                                            );
                                                            ref.invalidate(
                                                              SharedResources
                                                                  .salesByLocationNotifierProvider,
                                                            );
                                                            printOutPdf.addPage(
                                                              pw.Page(
                                                                pageFormat:
                                                                    PdfPageFormat
                                                                        .a4
                                                                        .landscape,
                                                                margin:
                                                                    const pw.EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          20,
                                                                      vertical:
                                                                          32,
                                                                    ),
                                                                build: (context) {
                                                                  return pw.Row(
                                                                    children: [
                                                                      pw.Expanded(
                                                                        child: buildInvoiceBody(
                                                                          context,
                                                                          'CUSTOMER COPY',
                                                                          products,
                                                                          invoiceDraft
                                                                              .draft,
                                                                        ),
                                                                      ),
                                                                      pw.Container(
                                                                        margin: const pw.EdgeInsets.symmetric(
                                                                          horizontal:
                                                                              10,
                                                                        ),
                                                                        height:
                                                                            double.infinity,
                                                                        child: pw.VerticalDivider(
                                                                          color: PdfColor.fromInt(
                                                                            0xFF2D2A6E,
                                                                          ),
                                                                          thickness:
                                                                              1,
                                                                          borderStyle: pw
                                                                              .BorderStyle
                                                                              .dashed,
                                                                        ),
                                                                      ),
                                                                      pw.Expanded(
                                                                        child: buildInvoiceBody(
                                                                          context,
                                                                          'MERCHANT COPY',
                                                                          products,
                                                                          invoiceDraft
                                                                              .draft,
                                                                        ),
                                                                      ),
                                                                    ],
                                                                  );
                                                                },
                                                              ),
                                                            );
                                                            await Printing.layoutPdf(
                                                              onLayout:
                                                                  (
                                                                    format,
                                                                  ) => printOutPdf
                                                                      .save(),
                                                            );
                                                            setState(() {
                                                              ref.invalidate(
                                                                SharedResources
                                                                    .salesByLocationNotifierProvider,
                                                              );
                                                            });
                                                            if (context
                                                                .mounted) {
                                                              context.pop();
                                                            }
                                                          } catch (e) {
                                                            if (context
                                                                .mounted) {
                                                              showFToast(
                                                                context:
                                                                    context,
                                                                title: Text(
                                                                  'Insert Error',
                                                                ),
                                                                description: Text(
                                                                  'Error message: $e',
                                                                ),
                                                              );
                                                            }
                                                            debugPrint(
                                                              'Error occurred while trying to track inventory: $e',
                                                            );
                                                          } finally {
                                                            ref
                                                                    .read(
                                                                      SharedResources
                                                                          .threadActivityProvider
                                                                          .notifier,
                                                                    )
                                                                    .state =
                                                                false;
                                                            if (mounted) {
                                                              setState(
                                                                () =>
                                                                    _isGenerating =
                                                                        false,
                                                              );
                                                            }
                                                          }
                                                        }
                                                      },
                                                child: _isGenerating
                                                    ? const SizedBox(
                                                        width: 16,
                                                        height: 16,
                                                        child:
                                                            CircularProgressIndicator(
                                                              strokeWidth: 2,
                                                            ),
                                                      )
                                                    : Text('Generate'),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}
