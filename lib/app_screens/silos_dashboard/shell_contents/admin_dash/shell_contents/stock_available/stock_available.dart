import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/stock_at_location/printout.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class StockAvailable extends ConsumerStatefulWidget {
  const StockAvailable({super.key});

  @override
  ConsumerState<StockAvailable> createState() => _StockAvailableState();
}

class _StockAvailableState extends ConsumerState<StockAvailable>
    with TickerProviderStateMixin {
  final FSelectController<Location> locationController = FSelectController(
    toggleable: true,
  );
  FPopoverController? _tablePopoverController;
  FPopoverController? _filterPopoverController;
  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '${SharedResources.managerCompanySetting!.reportingCurrency} ',
  );
  String currentLocationId = '';
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tablePopoverController = FPopoverController(vsync: this);
    _filterPopoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _tablePopoverController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stockAvailableAsync = ref.watch(
      SharedResources.inventoryStreamProvider(currentLocationId),
    );
    final locationAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    final categoriesAsync = ref.watch(
      SharedResources.productCategoryNotifierProvider,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      color: context.theme.colors.background,
      alignment: Alignment.center,
      child: locationAsync.when(
        loading: () => LockedThread(),
        error: (error, stackTrace) => ErrorWidget(error),
        data: (locations) {
          return productsAsync.when(
            loading: () => LockedThread(),
            error: (error, stack) => Center(child: Text('Error: $error')),
            data: (referencedProducts) {
              return categoriesAsync.when(
                loading: () => LockedThread(),
                error: (error, stack) => Center(child: Text('Error: $error')),
                data: (categories) {
                  return stockAvailableAsync.when(
                    loading: () => LockedThread(),
                    error: (error, stack) =>
                        Center(child: Text('Error: $error')),
                    data: (inventoryItems) {
                      if (locations.isEmpty) {
                        return Center(
                          child: Column(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'No Location to Track',
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                child: FButton(
                                  variant: .outline,
                                  onPress: () {
                                    context.go('/admin/locations/create');
                                  },
                                  child: Text(
                                    'Create Location',
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      if (locations.isNotEmpty && referencedProducts.isEmpty) {
                        return Center(
                          child: Text('No products found to track'),
                        );
                      }
                      if (locations.isNotEmpty &&
                          referencedProducts.isNotEmpty &&
                          inventoryItems.isEmpty) {
                        return Center(
                          child: Text(
                            'No items found being tracked by locations',
                          ),
                        );
                      }
                      final filteredItems = inventoryItems.where((item) {
                        final product = referencedProducts.firstWhere(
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
                      }).toList()
                        ..sort((a, b) {
                          final nameA = referencedProducts
                                  .firstWhere(
                                    (p) => p.id == a.productId,
                                    orElse: () => Product.empty(),
                                  )
                                  .name
                                  .toLowerCase();
                          final nameB = referencedProducts
                                  .firstWhere(
                                    (p) => p.id == b.productId,
                                    orElse: () => Product.empty(),
                                  )
                                  .name
                                  .toLowerCase();
                          return nameA.compareTo(nameB);
                        });

                      return Column(
                        spacing: 30,
                        children: [
                          Row(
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
                                      'Stock Available',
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
                              Text(
                                "Total Inventory Value: ${formatter.format(calculateInventoryValue(referencedProducts, filteredItems))}",
                                style: context.theme.typography.sm.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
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
                                    ref.invalidate(
                                      SharedResources.inventoryStreamProvider,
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
                                  // Directly get the data from the providers' current state
                                  final products = productsAsync.valueOrNull;

                                  if (products == null ||
                                      filteredItems.isEmpty) {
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
                                              SharedResources
                                                  .threadActivityProvider
                                                  .notifier,
                                            )
                                            .state =
                                        true;
                                    
                                    // Filter inventory to only include items with qty > 0
                                    final printableItems = filteredItems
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
                                                printableItems,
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
                                        title: const Text(
                                          'Error during print operation',
                                        ),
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
                              FPopover(
                                popoverAnchor: .topCenter,
                                childAnchor: .bottomCenter,
                                control: FPopoverControl.managed(
                                  controller: _filterPopoverController,
                                ),
                                hideRegion: FPopoverHideRegion.none,
                                popoverBuilder: (context, _) => Padding(
                                  padding: const .only(
                                    left: 20,
                                    top: 14,
                                    right: 20,
                                    bottom: 10,
                                  ),
                                  child: SizedBox(
                                    width: 305,
                                    child: Column(
                                      mainAxisSize: .min,
                                      crossAxisAlignment: .start,
                                      children: [
                                        SizedBox(
                                          width: 300,
                                          child: FSelect<Location>.search(
                                            onReset: () {
                                              setState(() {
                                                currentLocationId = '';
                                              });
                                            },
                                            control: FSelectControl.managed(
                                              controller: locationController,
                                              onChange: (value) {
                                                if (locations.isEmpty) {
                                                  return;
                                                }
                                                setState(() {
                                                  if (value != null &&
                                                      currentLocationId !=
                                                          value.id) {
                                                    _filterPopoverController!
                                                        .toggle();
                                                  }
                                                  if (value != null &&
                                                      currentLocationId !=
                                                          value.id) {
                                                    currentLocationId =
                                                        value.id;
                                                  } else {
                                                    setState(() {
                                                      _filterPopoverController!
                                                          .toggle();
                                                    });
                                                    currentLocationId = '';
                                                  }
                                                });
                                              },
                                            ),
                                            filter: (query) => locations.where(
                                              (e) => e.name
                                                  .toLowerCase()
                                                  .startsWith(
                                                    query.toLowerCase(),
                                                  ),
                                            ),

                                            items: {
                                              for (final location in locations)
                                                location.name: location,
                                            },
                                            hint: 'Filter by Location',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                builder: (_, controller, _) => FButton.icon(
                                  onPress: () async {
                                    await controller.toggle();
                                    setState(() {});
                                  },
                                  child: controller.status.isDismissed
                                      ? Icon(FIcons.listFilterPlus)
                                      : Icon(FIcons.x),
                                ),
                              ),
                            ],
                          ),

                          Expanded(
                            child: InteractiveDataTable<InventoryItem>(
                              items: filteredItems,
                              actionsBuilder: (item) => FPopoverMenu(
                                control: FPopoverControl.managed(),
                                menu: [
                                  FItemGroup(
                                    children: [
                                      FItem(
                                        title: Text('View Footprint'),
                                        onPress: () {
                                          _tablePopoverController!.hide();
                                          context.push(
                                            '/admin/stock-available/footprint/${item.locationId}',
                                            extra: referencedProducts
                                                .firstWhere(
                                                  (e) => e.id == item.productId,
                                                  orElse: () => Product.empty(),
                                                ),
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
                                  title: 'Location',
                                  builder: (p) {
                                    final referencedLocation = locations
                                        .firstWhere(
                                          (location) =>
                                              location.id == p.locationId,
                                          orElse: () => Location.empty(),
                                        );
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        referencedLocation.name == ''
                                            ? 'N/A'
                                            : referencedLocation.name,
                                        style: context.theme.typography.sm
                                            .copyWith(
                                              color:
                                                  context.theme.colors.primary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    );
                                  },
                                  flex: 2,
                                ),
                                InteractiveTableColumn(
                                  title: 'Name',
                                  builder: (p) {
                                    final referencedProduct = referencedProducts
                                        .firstWhere(
                                          (product) =>
                                              product.id == p.productId,
                                          orElse: () => Product.empty(),
                                        );
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        referencedProduct.name == ''
                                            ? 'N/A'
                                            : referencedProduct.name,
                                        style: context.theme.typography.sm
                                            .copyWith(
                                              color:
                                                  context.theme.colors.primary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                      ),
                                    );
                                  },
                                  flex: 3,
                                ),
                                InteractiveTableColumn(
                                  title: 'Unit of Measure',
                                  builder: (p) {
                                    final referencedProduct = referencedProducts
                                        .firstWhere(
                                          (product) =>
                                              product.id == p.productId,
                                          orElse: () => Product.empty(),
                                        );
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                        referencedProduct.unitOfMeasurement ==
                                                ''
                                            ? 'N/A'
                                            : referencedProduct
                                                  .unitOfMeasurement,
                                        style: context.theme.typography.sm
                                            .copyWith(
                                              color:
                                                  context.theme.colors.primary,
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
                                      style: context.theme.typography.sm
                                          .copyWith(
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
                                      style: context.theme.typography.sm
                                          .copyWith(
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
                                      style: context.theme.typography.sm
                                          .copyWith(
                                            color: context.theme.colors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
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
                                              'yyyy-MM-dd HH:mm',
                                            ).format(p.lastRestockedAt!),
                                      style: context.theme.typography.sm
                                          .copyWith(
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
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

double calculateInventoryValue(
  List<Product> products,
  List<InventoryItem> inventory,
) {
  double total = 0;
  for (var product in products) {
    for (var item in inventory) {
      if (item.productId == product.id) {
        total +=
            product.costPrice! * (item.quantityOnHand + item.quantityReserved);
      }
    }
  }
  return total;
}
