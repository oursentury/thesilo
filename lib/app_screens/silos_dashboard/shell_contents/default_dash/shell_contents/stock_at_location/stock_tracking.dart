import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/stock_at_location/printout.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class StockTracking extends ConsumerStatefulWidget {
  const StockTracking({super.key});

  @override
  ConsumerState<StockTracking> createState() => _StockTrackingState();
}

class _StockTrackingState extends ConsumerState<StockTracking>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;

  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: "${SharedResources.managerCompanySetting!.reportingCurrency} ",
  );
  String searchQuery = '';
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _popoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _popoverController?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inventoryAsync = ref.watch(SharedResources.inventoryNotifierProvider);
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      color: context.theme.colors.background,
      alignment: Alignment.center,
      child: Column(
        spacing: 30,
        children: [
        SizedBox(
          width: double.infinity, // Ensure it takes full width
          child:RawScrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            child: SingleChildScrollView(
              controller: _scrollController,
              primary: false,
            scrollDirection: Axis.horizontal,
            child:  Row(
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
                      onPress: null,
                      child: Text(SharedResources.managerLocation!.name),
                    ),
                    FBreadcrumbItem(
                      current: true,
                      onPress: null,
                      child: Text(
                        'Inventory',
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.extension<Accent>().color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 400,
                  child: FTextField(
                    hint: 'Search name or model...',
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
                    setState(() {
                      ref.invalidate(SharedResources.inventoryNotifierProvider);
                    });
                  },
                  child: Icon(
                    FIcons.refreshCw,
                    color: context.theme.colors.primary,
                  ),
                ),
                FButton.icon(
                  onPress: () async {
                    // Directly get the data from the providers' current state
                    final inventory = inventoryAsync.valueOrNull;
                    final products = productsAsync.valueOrNull;

                    if (inventory == null ||
                        products == null ||
                        inventory.isEmpty) {
                      showFToast(
                        context: context,
                        title: const Text('No items to print'),
                        description: const Text(
                          'Please wait for the inventory to finish loading.',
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
                      
                      // Filter inventory to only include items with qty > 0
                      final filteredInventory = inventory
                          .where((item) => item.quantityOnHand > 0)
                          .toList();
                      
                      await Printing.layoutPdf(
                        onLayout: (PdfPageFormat format) async {
                          final pdf = pw.Document();

                          pdf.addPage(
                            pw.MultiPage(
                              // Use standard A4 or the provided format with explicit margins
                              pageFormat: format.copyWith(
                                marginBottom: 20,
                                marginTop: 20,
                                marginLeft: 20,
                                marginRight: 20,
                              ),
                              build: (pw.Context context) {
                                // Spread the list here
                                return buildStockTrackingBody(
                                  context,
                                  filteredInventory,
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
                    context.go('/clerk/stock-tracking/track-new-stock');
                  },
                  child: Icon(FIcons.plus, color: context.theme.colors.primary),
                ),
              ],
            ),
          ),),),
          Expanded(
            child: inventoryAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) =>
                  Center(child: Text('Inventory Tracking Error: $error')),
              data: (entriesPulled) {
                return productsAsync.when(
                  loading: () => LockedThread(),
                  error: (error, stack) =>
                      Center(child: Text('Products Retrieval Error: $error')),
                  data: (products) {
                    final entries = entriesPulled.where((item) {
                      final product = products.firstWhere(
                        (p) => p.id == item.productId,
                        orElse: () => Product.empty(),
                      );

                      final matchesSearch =
                          product.name.toLowerCase().contains(
                            searchQuery.toLowerCase(),
                          ) ||
                          product.skuBase.toLowerCase().contains(
                            searchQuery.toLowerCase(),
                          );

                      return matchesSearch;
                    }).toList();
                    if (entries.isEmpty) {
                      return Center(
                        child: Column(
                          spacing: 10,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Inventory is empty',
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                              ),
                            ),
                            SizedBox(
                              width: 115,
                              child: FButton(
                                variant: .outline,
                                onPress: () {
                                  context.go(
                                    '/clerk/stock-tracking/track-new-stock',
                                  );
                                },
                                child: Text(
                                  'Open Stock',
                                  style: context.theme.typography.sm.copyWith(
                                    color: context.theme
                                        .extension<Accent>()
                                        .color,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    return InteractiveDataTable<InventoryItem>(
                      items: entries,
                      actionsBuilder: (inventoryItem) => FPopoverMenu(
                        control: FPopoverControl.managed(),
                        menu: [
                          FItemGroup(
                            children: [
                              FItem(
                                title: const Text('Adjust Reorder Level'),
                                onPress: () {
                                  _popoverController!.hide();
                                },
                              ),
                              FItem(
                                title: const Text('Change Bin Location'),
                                onPress: () {
                                  _popoverController!.hide();
                                },
                              ),
                            ],
                          ),
                          FItemGroup(
                            children: [
                              FItem(
                                title: const Text('View Product\'s Footprint'),
                                onPress: () {
                                  _popoverController!.hide();
                                  context.push(
                                    '/clerk/stock-tracking/footprint/${inventoryItem.locationId}',
                                    extra: products.firstWhere(
                                      (e) => e.id == inventoryItem.productId,
                                      orElse: () => Product.empty(),
                                    ),
                                  );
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
                          title: 'Name',
                          builder: (p) {
                            final referencedProduct = products.firstWhere(
                              (product) => product.id == p.productId,
                              orElse: () => Product.empty(),
                            );
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                referencedProduct.name == ''
                                    ? 'N/A'
                                    : referencedProduct.name,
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
                          title: 'Unit of Measure',
                          builder: (p) {
                            final referencedProduct = products.firstWhere(
                              (product) => product.id == p.productId,
                              orElse: () => Product.empty(),
                            );
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                referencedProduct.unitOfMeasurement == ''
                                    ? 'N/A'
                                    : referencedProduct.unitOfMeasurement,
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          },
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Qty On Hand',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.quantityOnHand.toString(),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Qty Reserved',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.quantityReserved.toString(),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Reorder Level',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.reorderLevel.toString(),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Bin Location',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              (p.binLocation == '' || p.binLocation == null)
                                  ? 'N/A'
                                  : p.binLocation!.toString(),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Cost Price',
                          builder: (p) {
                            final referencedProduct = products.firstWhere(
                              (product) => product.id == p.productId,
                              orElse: () => Product.empty(),
                            );
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                formatter.format(referencedProduct.costPrice),
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            );
                          },
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Last Restocked At',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.lastRestockedAt == null
                                  ? 'N/A'
                                  : DateFormat(
                                      'yyyy-MM-dd HH:mm:ss',
                                    ).format(p.lastRestockedAt!),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 1,
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
