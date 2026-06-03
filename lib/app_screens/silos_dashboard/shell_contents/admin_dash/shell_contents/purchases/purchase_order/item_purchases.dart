import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/purchase_order/purchases_printout.dart';

class PurchaseOrders extends ConsumerStatefulWidget {
  const PurchaseOrders({super.key});

  @override
  ConsumerState<PurchaseOrders> createState() => _PurchaseOrdersState();
}

class _PurchaseOrdersState extends ConsumerState<PurchaseOrders>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
  final _startController = FDateFieldController(
    validator: (date) => switch (date) {
      null => 'Please select a start date',
      final date when date.isAfter(DateTime.now()) =>
        'Start date must be in the past',
      _ => null,
    },
  );
  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '${SharedResources.managerCompanySetting!.reportingCurrency} ',
  );

  DateTime endDate = DateTime.now();
  late final _endController = FDateFieldController(
    date: endDate,
  );
  String searchQuery = '';
  final FSelectController<Location> _locationController = FSelectController(
    toggleable: true,
  );

  final _scrollController = ScrollController();
  String currentLocationId = '';

  @override
  void initState() {
    super.initState();
    _popoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _startController.dispose();
    _endController.dispose();
    _popoverController?.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final purchasesAsync = ref.watch(SharedResources.purchasesNotifierProvider);
    final suppliersAsync = ref.watch(SharedResources.suppliersNotifierProvider);
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    return purchasesAsync.when(
      loading: () => LockedThread(),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data: (purchases) {
        return locationsAsync.when(
          loading: () => LockedThread(),
          error: (error, stack) => Center(child: Text('Error: $error')),
          data: (locations) {
            return suppliersAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (suppliers) {
                final filteredPurchases = purchases.where((purchase) {
                  final matchesDate =
                      purchase.orderedAt.isAfter(
                        _startController.value ??
                            DateTime.now().subtract(const Duration(days: 1)),
                      ) &&
                      purchase.orderedAt.isBefore(_endController.value == null
                          ? endDate.add(const Duration(days: 1))
                          : _endController.value!.add(const Duration(days: 1)));

                  if (!matchesDate) return false;

                  if (currentLocationId.isNotEmpty &&
                      purchase.targetLocationId != currentLocationId)
                    return false;

                  if (searchQuery.isNotEmpty) {
                    final supplier = suppliers.firstWhere(
                      (s) => s.id == purchase.supplierId,
                      orElse: () => Supplier.empty(),
                    );
                    final matchesSearch =
                        purchase.orderNumber.toLowerCase().contains(
                          searchQuery,
                        ) ||
                        supplier.name.toLowerCase().contains(searchQuery) ||
                        (purchase.invoiceNumber?.toLowerCase().contains(
                              searchQuery,
                            ) ??
                            false);
                    if (!matchesSearch) return false;
                  }

                  return true;
                }).toList();
                purchases = filteredPurchases;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  color: context.theme.colors.background,
                  alignment: Alignment.center,
                  child: Column(
                    spacing: 30,
                    children: [
                    RawScrollbar(
                      controller: _scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _scrollController,
                        primary: false,
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          spacing: 10,
                          children: [
                            const SizedBox(width: 10),
                            FBreadcrumb(
                              children: [
                                FBreadcrumbItem(
                                  onPress: null,
                                  child: const Text('The Silo'),
                                ),
                                FBreadcrumbItem(
                                  current: true,
                                  onPress: null,
                                  child: Text(
                                    'Purchases',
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
                              width: 250,
                              child: FTextField(
                                hint: 'Search...',
                                control: FTextFieldControl.managed(
                                  onChange: (value) {
                                    setState(() {
                                      searchQuery = value.text.toLowerCase();
                                    });
                                  },
                                ),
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
                            FButton.icon(
                              onPress: () {
                                setState(() {
                                  ref.invalidate(
                                    SharedResources.purchasesNotifierProvider,
                                  );
                                });
                              },
                              child: Icon(
                                FIcons.refreshCw,
                                color: context.theme.colors.primary,
                              ),
                            ),
                            FButton.icon(
                              onPress: () async {
                                final suppliers = suppliersAsync.valueOrNull;
                                final locationsList = locationsAsync.valueOrNull;

                                if (suppliers == null || locationsList == null || purchases.isEmpty) {
                                  showFToast(
                                    context: context,
                                    title: const Text('No purchases to print'),
                                    description: const Text(
                                      'Please wait for the purchases data to finish loading.',
                                    ),
                                  );
                                  return;
                                }

                                try {
                                  ref
                                          .read(
                                            SharedResources.threadActivityProvider.notifier,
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
                                            return buildPurchasesPrintoutBody(
                                              context,
                                              purchases,
                                              suppliers,
                                              locationsList,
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
                                            SharedResources.threadActivityProvider.notifier,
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
                            FButton.icon(
                              onPress: () {
                                context.go(
                                  '/admin/purchase-orders/generate-order',
                                );
                              },
                              child: Icon(
                                FIcons.plus,
                                color: context.theme.colors.primary,
                              ),
                            ),
                          ],
                        )),
                      ),

                      if (purchases.isEmpty) ...[
                        Center(child: Text('No Purchases found')),
                      ] else ...[
                        Expanded(
                          child: InteractiveDataTable<PurchaseOrder>(
                            items: purchases,
                            actionsBuilder: (purchase) => FPopoverMenu(
                              control: FPopoverControl.managed(),
                              menu: [
                                if (purchase.status == POStatus.pending)
                                  FItemGroup(
                                    children: [
                                      FItem(
                                        title: Text('Finalize Order'),
                                        onPress: () {
                                          context.push(
                                            '/admin/purchase-orders/finalize-order/',
                                            extra: purchase,
                                          );
                                        },
                                      ),
                                    ],
                                  ),
                                FItemGroup(
                                  children: [
                                    FItem(
                                      title: Text('View Ordered Items'),
                                      onPress: () {
                                        context.push(
                                          '/admin/purchase-orders/line-items/${purchase.orderNumber}',
                                          extra: purchase.items,
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ],
                              builder: (context, controller, child) =>
                                  FButton.icon(
                                    variant: .ghost,
                                    onPress: controller.toggle,
                                    child: const Icon(FIcons.ellipsis),
                                  ),
                            ),
                            columns: [
                              InteractiveTableColumn(
                                title: 'Order Number',
                                builder: (l) => Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    l.orderNumber,
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                flex: 2,
                              ),
                              InteractiveTableColumn(
                                title: 'Invoice Number',
                                builder: (l) => Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    (l.invoiceNumber == null ||
                                            l.invoiceNumber!.isEmpty)
                                        ? 'NOT PROVIDED YET'
                                        : l.invoiceNumber!,
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                flex: 2,
                              ),
                              InteractiveTableColumn(
                                title: 'Supplier',
                                builder: (l) => Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    suppliers
                                        .firstWhere(
                                          (element) =>
                                              element.id == l.supplierId,
                                        )
                                        .name,
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                flex: 3,
                              ),
                              InteractiveTableColumn(
                                title: 'Status',
                                builder: (l) {
                                  return Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      l.status.value,
                                      style: context.theme.typography.sm
                                          .copyWith(
                                            color: context.theme.colors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  );
                                },
                                flex: 1,
                              ),
                              InteractiveTableColumn(
                                title: 'Ordered At',
                                builder: (l) => Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    DateFormat(
                                      'yyyy-MM-dd',
                                    ).format(l.orderedAt),
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                flex: 1,
                              ),
                              InteractiveTableColumn(
                                title: 'Received At',
                                builder: (l) => Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    l.receivedAt != null
                                        ? DateFormat(
                                            'yyyy-MM-dd',
                                          ).format(l.receivedAt!)
                                        : 'NOT RECEIVED',
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                flex: 1,
                              ),
                              InteractiveTableColumn(
                                title: 'Target Location',
                                builder: (l) => Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    locations
                                        .firstWhere(
                                          (element) =>
                                              element.id == l.targetLocationId,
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
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

double calculatePurchaseValue(List<PurchaseOrder> purchase) {
  double total = 0;
  for (var order in purchase) {
    for (var item in order.items) {
      total += item.unitCostAtReceipt * item.qtyReceived;
    }
  }
  return total;
}
