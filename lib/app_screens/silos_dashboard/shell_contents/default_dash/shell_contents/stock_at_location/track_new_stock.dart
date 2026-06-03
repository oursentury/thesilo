import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/custom_widgets/loading_widget.dart';
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

class TrackNewStock extends ConsumerStatefulWidget {
  const TrackNewStock({super.key});

  @override
  ConsumerState<TrackNewStock> createState() => _TrackNewStockState();
}

class _TrackNewStockState extends ConsumerState<TrackNewStock>
    with TickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<Product> _productController = FSelectController();
  final TextEditingController _qtyOnHandController = TextEditingController();
  final TextEditingController _qtyReservedController = TextEditingController();
  final TextEditingController _reorderLevelController = TextEditingController();
  final TextEditingController _binLocationController = TextEditingController();
  final String _inventoryId = Uuid().v4();

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);

    return Form(
      key: _formKey,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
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
                      child: Text(SharedResources.managerLocation!.name),
                    ),
                    FBreadcrumbItem(
                      onPress: null,
                      child: const Text('Inventory'),
                    ),
                    FBreadcrumbItem(
                      current: true,
                      onPress: null,
                      child: Text(
                        'Track New Stock',
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.extension<Accent>().color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const Expanded(child: SizedBox()),
                FButton.icon(
                  onPress: () {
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
                      padding: EdgeInsetsGeometry.only(bottom: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.theme.colors.border,
                          borderRadius: BorderRadius.all(Radius.circular(7)),
                        ),
                        child: Center(
                          child: Text(
                            'Nothing to display here.',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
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
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 24,
                            children: [
                              SizedBox(
                                width: 400,
                                child: productsAsync.when(
                                  loading: () => LoadingWidget(),
                                  error: (error, stack) =>
                                      Center(child: Text('Error: $error')),
                                  data: (products) {
                                    final filtered = products.where((e) => e.isActive == true).toList();
                                    return FSelect<Product>.search(
                                      control: FSelectControl.managed(
                                        controller: _productController,
                                      ),
                                      label: Text('Product'),
                                      validator: (value) {
                                        if (_productController.value == null) {
                                          return 'Please select a product to begin tracking';
                                        }
                                        return null;
                                      },
                                      items: {
                                        for (final product in filtered)
                                          '${product.name} (SKU: ${product.skuBase})':
                                              product,
                                      },
                                      filter: (query) {
                                        if (query.isEmpty) return filtered;
                                        return filtered.where(
                                          (e) =>
                                              e.name.toLowerCase().contains(
                                                query.toLowerCase(),
                                              ) ||
                                              e.skuBase.toLowerCase().contains(
                                                query.toLowerCase(),
                                              ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _qtyOnHandController,
                                  ),
                                  autovalidateMode: AutovalidateMode.onUnfocus,
                                  label: Text('Quantity On Hand'),
                                  hint: 'e.g. 2',
                                  description: Text(
                                    'This data cannot be manually changed after creation',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Quantity On Hand is required';
                                    }
                                    if (double.tryParse(value) == null) {
                                      return 'Quantity On Hand must be a number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _qtyReservedController,
                                  ),
                                  label: Text('Quantity Reserved'),
                                  hint: 'e.g. 0',
                                  autovalidateMode: AutovalidateMode.onUnfocus,
                                  description: Text(
                                    'This data cannot be manually changed after creation. This is value is deduced from items moved out or into the location but has not been confirmed.',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Quantity Reserved is required';
                                    }
                                    if (double.tryParse(value) == null) {
                                      return 'Quantity Reserved must be a number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _reorderLevelController,
                                  ),
                                  label: Text('Reorder Level'),
                                  hint: 'e.g 5',
                                  autovalidateMode: AutovalidateMode.onUnfocus,
                                  description: Text(
                                    'This is the minimum quantity of stock that should be kept in the location to avoid stockouts. It should be a positive number.',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Reorder Level is required';
                                    }
                                    if (double.tryParse(value) == null) {
                                      return 'Reorder Level must be a number';
                                    }
                                    if (double.parse(value) < 0) {
                                      return 'Reorder Level must be a positive number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _binLocationController,
                                  ),
                                  label: Text('Bin Location'),
                                  hint: 'e.g. Shelf A1',
                                  description: Text(
                                    'Exact location/aisle where the stock is stored.',
                                  ),
                                ),
                              ),
                              SizedBox(height: 110),
                            ],
                          ),
                        ),
                        Container(
                          color: context.theme.colors.background,
                          width: 400,
                          height: 100,
                          child: Row(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              FButton(
                                variant: .outline,
                                onPress: () {
                                  setState(() {
                                    ref.invalidate(
                                      SharedResources.productsNotifierProvider,
                                    );
                                  });
                                  context.pop();
                                },
                                child: Text('Cancel'),
                              ),
                              FButton(
                                onPress: () async {
                                  if (_formKey.currentState!.validate()) {
                                    ref
                                            .read(
                                              SharedResources
                                                  .threadActivityProvider
                                                  .notifier,
                                            )
                                            .state =
                                        true;
                                    try {
                                      final newInventory = InventoryItem(
                                        id: _inventoryId,
                                        companyId: SharedResources
                                            .managerProfile!
                                            .companyId!,
                                        locationId:
                                            SharedResources.managerLocation!.id,
                                        productId: _productController.value!.id,
                                        quantityOnHand: double.parse(
                                          _qtyOnHandController.text,
                                        ),
                                        quantityReserved: double.parse(
                                          _qtyReservedController.text,
                                        ),
                                        reorderLevel: double.parse(
                                          _reorderLevelController.text,
                                        ),
                                        binLocation:
                                            _binLocationController.text,
                                        lastRestockedAt: null,
                                      );
                                      debugPrint('$newInventory');
                                      await ref
                                          .read(
                                            SharedResources
                                                .inventoryRepositoryProvider,
                                          )
                                          .trackInventoryItem(newInventory);
                                      setState(() {
                                        ref.invalidate(
                                          SharedResources
                                              .inventoryNotifierProvider,
                                        );
                                      });
                                      if (context.mounted) {
                                        context.pop();
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        showFToast(
                                          context: context,
                                          title: Text('Insert Error'),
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
                                    }
                                  }
                                },
                                child: Text('Track'),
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
  }
}
