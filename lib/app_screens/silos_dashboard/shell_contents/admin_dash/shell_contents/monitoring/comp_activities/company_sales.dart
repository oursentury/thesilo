import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/printout/draft_notifier.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/printout/invoice_print.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/printout/sales_printout.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/theme/theme_extensions.dart';

class CompanyProductSales extends ConsumerStatefulWidget {
  const CompanyProductSales({super.key});

  @override
  ConsumerState<CompanyProductSales> createState() =>
      _CompanyProductSalesState();
}

class _CompanyProductSalesState extends ConsumerState<CompanyProductSales>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;

  final _scrollController = ScrollController();
  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '${SharedResources.managerCompanySetting!.reportingCurrency} ',
  );

  String searchQuery = '';
  final _startController = FDateFieldController();
  DateTime endDate = DateTime.now();
  late final _endController = FDateFieldController(
    date: endDate,
  );
  final FSelectController<Location> _locationController = FSelectController(
    toggleable: true,
  );
  String currentLocationId = '';

  @override
  void initState() {
    super.initState();
    _popoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _popoverController?.dispose();
    _startController.dispose();
    _endController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final printOutPdf = pw.Document();
    final productSalesAsync = ref.watch(SharedResources.salesNotifierProvider);
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);

    return locationsAsync.when(
      error: (e, stack) => Text('Error: $e'),
      loading: () => const LockedThread(),
      data: (locations) {
        return productSalesAsync.when(
          loading: () => LockedThread(),
          error: (error, stack) =>
              Center(child: Text('Product Sales Error: $error')),
          data: (sales) {
            final entries = sales.where((item) {
              final startDate = _startController.value;
              if (startDate != null && item.invoiceDate.isBefore(startDate))
                return false;
              if (item.invoiceDate.isAfter(
                _endController.value == null ? endDate.add(const Duration(days: 1)) : _endController.value!.add(const Duration(days: 1)),
              ))
                return false;
              if (currentLocationId.isNotEmpty &&
                  item.locationId != currentLocationId)
                return false;

              final matchesSearch =
                  item.customerNameSnapshot.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ) ||
                  item.invoiceNumber.toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  );

              return matchesSearch;
            }).toList();
            if (entries.isEmpty) {
              return Column(
                  spacing: 10,
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                  Container(
                    padding: EdgeInsets.fromLTRB(10, 10, 10, 10),
                    width: double.infinity, // Ensure it takes full width
                    child: RawScrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        primary: false,
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 10,
                          children: [
                            FBreadcrumb(
                              children: [
                                FBreadcrumbItem(
                                  onPress: null,
                                  child: const Text('The Silo'),
                                ),
                                FBreadcrumbItem(
                                  onPress: null,
                                  child: Text(
                                    SharedResources.managerCompany!.name,
                                  ),
                                ),
                                FBreadcrumbItem(
                                  current: true,
                                  onPress: null,
                                  child: Text(
                                    'Product Sales',
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme
                                          .extension<Accent>()
                                          .color,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              "Value: ${formatter.format(calculateSaleValue(entries))}",
                              style: context.theme.typography.sm.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(
                              width: 200,
                              child: FDateField(
                                control: FDateFieldControl.managed(
                                  controller: _startController,
                                  onChange: (value) {
                                    setState(() {
                                    });
                                  },
                                ),
                              ),
                            ),
                            Text(
                              "to",
                              style: context.theme.typography.sm.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(
                              width: 200,
                              child: FDateField(
                                control: FDateFieldControl.managed(
                                  controller: _endController,
                                  onChange: (value) {
                                    setState(() {});
                                  },
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 300,
                              child: FSelect<Location>.search(
                                items: {
                                  for (final loc in locations) loc.name: loc,
                                },
                                control: FSelectControl.managed(
                                  controller: _locationController,
                                  onChange: (value) {
                                    setState(() {
                                      currentLocationId = value?.id ?? '';
                                    });
                                  },
                                ),
                                onReset: () {
                                  setState(() {
                                    currentLocationId = '';
                                  });
                                },
                                filter: (s) => s.isEmpty
                                    ? locations
                                    : locations.where(
                                        (l) => l.name.toLowerCase().contains(
                                          s.toLowerCase(),
                                        ),
                                      ),
                                hint: 'Filter by location',
                              ),
                            ),
                            SizedBox(
                              width: 400,
                              child: FTextField(
                                hint:
                                    'Search customer name or invoice number...',
                                control: FTextFieldControl.managed(
                                  onChange: (value) {
                                    setState(() {
                                      searchQuery = value.text;
                                    });
                                  },
                                ),
                              ),
                            ),

                            FButton.icon(
                              onPress: () {
                                ref
                                        .read(
                                          SharedResources
                                              .threadActivityProvider
                                              .notifier,
                                        )
                                        .state =
                                    true;
                                setState(() {
                                  ref.invalidate(
                                    SharedResources
                                        .salesByLocationNotifierProvider,
                                  );
                                });
                                ref
                                        .read(
                                          SharedResources
                                              .threadActivityProvider
                                              .notifier,
                                        )
                                        .state =
                                    false;
                              },
                              child: Icon(
                                FIcons.refreshCw,
                                color: context.theme.colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                    Text(
                      'No sale has been made yet',
                      style: context.theme.typography.sm.copyWith(
                        color: context.theme.colors.primary,
                      ),
                    ),
                    SizedBox(
                      width: 115,
                      child: FButton(
                        variant: .outline,
                        onPress: () {
                          context.go('/clerk/product-sales/generate-invoice');
                        },
                        child: Text(
                          'Sell Item',
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.extension<Accent>().color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
            }
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
              color: context.theme.colors.background,
              alignment: Alignment.center,
              child: Column(
                spacing: 30,
                children: [
                  SizedBox(
                    width: double.infinity, // Ensure it takes full width
                    child: RawScrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        primary: false,
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 10,
                          children: [
                            FBreadcrumb(
                              children: [
                                FBreadcrumbItem(
                                  onPress: null,
                                  child: const Text('The Silo'),
                                ),
                                FBreadcrumbItem(
                                  onPress: null,
                                  child: Text(
                                    SharedResources.managerCompany!.name,
                                  ),
                                ),
                                FBreadcrumbItem(
                                  current: true,
                                  onPress: null,
                                  child: Text(
                                    'Product Sales',
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme
                                          .extension<Accent>()
                                          .color,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              "Value: ${formatter.format(calculateSaleValue(entries))}",
                              style: context.theme.typography.sm.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(
                              width: 200,
                              child: FDateField(
                                control: FDateFieldControl.managed(
                                  controller: _startController,
                                  onChange: (value) {
                                    setState(() {});
                                  },
                                ),
                              ),
                            ),
                            Text(
                              "to",
                              style: context.theme.typography.sm.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            SizedBox(
                              width: 200,
                              child: FDateField(
                                control: FDateFieldControl.managed(
                                  controller: _endController,
                                  onChange: (value) {
                                    setState(() {});
                                  },
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 300,
                              child: FSelect<Location>.search(
                                items: {
                                  for (final loc in locations) loc.name: loc,
                                },
                                control: FSelectControl.managed(
                                  controller: _locationController,
                                  onChange: (value) {
                                    setState(() {
                                      currentLocationId = value?.id ?? '';
                                    });
                                  },
                                ),
                                onReset: () {
                                  setState(() {
                                    currentLocationId = '';
                                  });
                                },
                                filter: (s) => s.isEmpty
                                    ? locations
                                    : locations.where(
                                        (l) => l.name.toLowerCase().contains(
                                          s.toLowerCase(),
                                        ),
                                      ),
                                hint: 'Filter by location',
                              ),
                            ),
                            SizedBox(
                              width: 400,
                              child: FTextField(
                                hint:
                                    'Search customer name or invoice number...',
                                control: FTextFieldControl.managed(
                                  onChange: (value) {
                                    setState(() {
                                      searchQuery = value.text;
                                    });
                                  },
                                ),
                              ),
                            ),

                            FButton.icon(
                              onPress: () {
                                ref
                                        .read(
                                          SharedResources
                                              .threadActivityProvider
                                              .notifier,
                                        )
                                        .state =
                                    true;
                                setState(() {
                                  ref.invalidate(
                                    SharedResources
                                        .salesByLocationNotifierProvider,
                                  );
                                });
                                ref
                                        .read(
                                          SharedResources
                                              .threadActivityProvider
                                              .notifier,
                                        )
                                        .state =
                                    false;
                              },
                              child: Icon(
                                FIcons.refreshCw,
                                color: context.theme.colors.primary,
                              ),
                            ),
                            FButton.icon(
                              onPress: () async {
                                final products = productsAsync.valueOrNull;

                                if (products == null || entries.isEmpty) {
                                  showFToast(
                                    context: context,
                                    title: const Text('No sales to print'),
                                    description: const Text(
                                      'Please wait for the sales data to finish loading.',
                                    ),
                                  );
                                  return;
                                }

                                try {
                                  ref
                                          .read(
                                            SharedResources
                                                .threadActivityProvider
                                                .notifier,
                                          )
                                          .state =
                                      true;

                                  await Printing.layoutPdf(
                                    onLayout: (PdfPageFormat format) async {
                                      final pdf = pw.Document();

                                      pdf.addPage(
                                        pw.MultiPage(
                                          pageFormat: format.copyWith(
                                            marginBottom: 20,
                                            marginTop: 20,
                                            marginLeft: 20,
                                            marginRight: 20,
                                          ),
                                          build: (pw.Context context) {
                                            return buildSalesPrintoutBody(
                                              context,
                                              entries,
                                              products,
                                            );
                                          },
                                        ),
                                      );

                                      return pdf.save();
                                    },
                                  );
                                } catch (e) {
                                  if (context.mounted) {
                                    showFToast(
                                      context: context,
                                      title: const Text('Error during print operation'),
                                      description: Text('Error: $e'),
                                    );
                                  }
                                } finally {
                                  ref
                                          .read(
                                            SharedResources
                                                .threadActivityProvider
                                                .notifier,
                                          )
                                          .state =
                                      false;
                                }
                              },
                              child: Icon(
                                FIcons.printer,
                                color: context.theme.colors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InteractiveDataTable<Sale>(
                      items: entries,
                      actionsBuilder: (sale) => FPopoverMenu(
                        control: FPopoverControl.managed(),
                        menu: [
                          FItemGroup(
                            children: [
                              FItem(
                                title: Text('View Sold Items'),
                                onPress: () {
                                  _popoverController!.hide();
                                  context.push(
                                    '/admin/sales/sold-items/${sale.invoiceNumber}',
                                    extra: sale.items,
                                  );
                                },
                              ),
                              FItem(
                                title: Text('Reprint Invoice'),
                                onPress: () async {
                                  ref
                                          .read(
                                            SharedResources
                                                .threadActivityProvider
                                                .notifier,
                                          )
                                          .state =
                                      true;
                                  try {
                                    final InvoiceDraft draft = InvoiceDraft(
                                      sale: sale,
                                      soldItems: sale.items,
                                    );
                                    _popoverController!.hide();
                                    productsAsync.when(
                                      loading: () => LockedThread(),
                                      error: (error, stack) => showFToast(
                                        context: context,
                                        title: Text(
                                          'Error while trying to reprint invoice: $error',
                                        ),
                                      ),
                                      data: (products) async {
                                        printOutPdf.addPage(
                                          pw.Page(
                                            pageFormat:
                                                PdfPageFormat.a4.landscape,
                                            margin:
                                                const pw.EdgeInsets.symmetric(
                                                  horizontal: 20,
                                                  vertical: 32,
                                                ),
                                            build: (context) {
                                              return pw.Row(
                                                children: [
                                                  pw.Expanded(
                                                    child: buildInvoiceBody(
                                                      context,
                                                      'CUSTOMER COPY',
                                                      products,
                                                      draft,
                                                    ),
                                                  ),
                                                  pw.Container(
                                                    margin:
                                                        const pw.EdgeInsets.symmetric(
                                                          horizontal: 10,
                                                        ),
                                                    height: double.infinity,
                                                    child: pw.VerticalDivider(
                                                      color: PdfColor.fromInt(
                                                        0xFF2D2A6E,
                                                      ),
                                                      thickness: 1,
                                                      borderStyle:
                                                          pw.BorderStyle.dashed,
                                                    ),
                                                  ),
                                                  pw.Expanded(
                                                    child: buildInvoiceBody(
                                                      context,
                                                      'MERCHANT COPY',
                                                      products,
                                                      draft,
                                                    ),
                                                  ),
                                                ],
                                              );
                                            },
                                          ),
                                        );
                                        await Printing.layoutPdf(
                                          onLayout: (format) =>
                                              printOutPdf.save(),
                                        );
                                      },
                                    );
                                  } catch (e) {
                                    showFToast(
                                      context: context,
                                      title: Text(
                                        'Error while trying to reprint invoice: $e',
                                      ),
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
                                  }
                                },
                              ),
                            ],
                          ),
                          FItemGroup(
                            children: [
                              FItem(
                                title: Text('View Customer'),
                                onPress: () {
                                  context.push(
                                    '/admin/customers',
                                    extra: sale.customerNameSnapshot,
                                  );
                                  _popoverController!.hide();
                                },
                              ),
                            ],
                          ),
                        ],
                        builder: (context, controller, child) => FButton.icon(
                          variant: .ghost,
                          onPress: controller.toggle,
                          child: const Icon(FIcons.ellipsis),
                        ),
                      ),
                      columns: [
                        InteractiveTableColumn(
                          title: 'Location',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              locations
                                  .firstWhere(
                                    (loc) => loc.id == p.locationId,
                                    orElse: () => Location.empty(),
                                  )
                                  .name,
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Customer Name',
                          builder: (p) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                p.customerNameSnapshot,
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          },
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Customer Phone',
                          builder: (p) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                p.customerPhoneSnapshot ?? 'N/A',
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          },
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Customer Email',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.customerEmailSnapshot ?? 'N/A',
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Customer Address',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.customerAddressSnapshot,
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 3,
                        ),
                        InteractiveTableColumn(
                          title: 'Invoice Date',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              DateFormat(
                                'dd/MM/yyyy HH:mm',
                              ).format(p.invoiceDate),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Attendant',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.metadata['sales_attendant'],
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Status',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.status,
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

double calculateSaleValue(List<Sale> sale) {
  double total = 0;
  for (var order in sale) {
    for (var item in order.items) {
      total += item.total;
    }
  }
  return total;
}
