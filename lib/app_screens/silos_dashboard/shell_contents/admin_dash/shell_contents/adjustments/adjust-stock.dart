import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';

class AdjustStock extends ConsumerStatefulWidget {
  const AdjustStock({super.key});

  @override
  ConsumerState<AdjustStock> createState() => _AdjustStockState();
}

class _AdjustStockState extends ConsumerState<AdjustStock> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<Location> _branchController =
      FSelectController<Location>();
  final FSelectController<Product> _productController =
      FSelectController<Product>();
  final TextEditingController _qtyBeforeController = TextEditingController();
  final TextEditingController _qtyAfterController = TextEditingController();
  final TextEditingController _qtyChangeController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final String _adjustmentId = Uuid().v4();
  bool _hasSelectedTargetBranch = false;
  String _currentlySelectedBranch = '';

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    final inventoryAsync = ref.watch(
      SharedResources.inventoryStreamProvider(_currentlySelectedBranch),
    );
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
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
                      onPress: () {
                        context.pop();
                      },
                      child: const Text('Adjustments'),
                    ),
                    FBreadcrumbItem(
                      current: true,
                      onPress: null,
                      child: Text(
                        'Adjust Stock',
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
              child: locationsAsync.when(
                loading: () => LockedThread(),
                error: (error, stackTrace) =>
                    Center(child: Text(error.toString())),
                data: (locations) {
                  if (locations.isEmpty) {
                    return Center(child: Text('No locations in this Company'));
                  }
                  return productsAsync.when(
                    loading: () => LockedThread(),
                    error: (error, stackTrace) =>
                        Center(child: Text(error.toString())),
                    data: (products) {
                      if (products.isEmpty) {
                        return Center(
                          child: Text('No products in this Company'),
                        );
                      }
                      return inventoryAsync.when(
                        loading: () => LockedThread(),
                        error: (error, stackTrace) =>
                            Center(child: Text(error.toString())),
                        data: (inventories) {
                          if (inventories.isEmpty) {
                            return Center(
                              child: Text(
                                'No inventory is being tracked in this Company',
                              ),
                            );
                          }
                          return Row(
                            spacing: 10,
                            children: [
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsetsGeometry.only(bottom: 20),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: context.theme.colors.border,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(7),
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        'Nothing to display here.',
                                        style: context.theme.typography.sm
                                            .copyWith(
                                              color:
                                                  context.theme.colors.primary,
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
                                            child: FSelect<Location>.search(
                                              items: {
                                                for (final location
                                                    in locations)
                                                  location.name: location,
                                              },
                                              control: FSelectControl.managed(
                                                controller: _branchController,
                                                onChange: (value) {
                                                  if (value != null) {
                                                    setState(() {
                                                      _currentlySelectedBranch =
                                                          value.id;
                                                      _hasSelectedTargetBranch =
                                                          true;
                                                    });
                                                  }
                                                },
                                              ),
                                              filter: (s) {
                                                return s.isEmpty
                                                    ? locations
                                                    : locations.where((
                                                        location,
                                                      ) {
                                                        return location.name
                                                            .toLowerCase()
                                                            .startsWith(
                                                              s.toLowerCase(),
                                                            );
                                                      });
                                              },
                                              label: Text('Target Branch'),
                                              autovalidateMode:
                                                  AutovalidateMode.onUnfocus,
                                              validator: (value) {
                                                if (_branchController.value ==
                                                    null) {
                                                  return 'Please select a target branch';
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FSelect<Product>.search(
                                              items: {
                                                for (final product in products)
                                                  '${product.name} (SKU: ${product.skuBase})': product,
                                              },
                                              control: FSelectControl.managed(
                                                controller: _productController,
                                                onChange: (value) {
                                                  if (value == null) {
                                                    return;
                                                  }
                                                  if (_branchController.value ==
                                                      null) {
                                                    return;
                                                  }
                                                  _qtyBeforeController
                                                      .text = inventories
                                                      .firstWhere(
                                                        (e) =>
                                                            (e.productId ==
                                                                value.id &&
                                                            e.locationId ==
                                                                _branchController
                                                                    .value!
                                                                    .id),
                                                      )
                                                      .quantityOnHand
                                                      .toString();
                                                },
                                              ),
                                              filter: (s) {
                                                return s.isEmpty
                                                    ? products
                                                    : products.where((product) {
                                                        return product.skuBase
                                                            .toLowerCase()
                                                            .startsWith(
                                                              s.toLowerCase(),
                                                            );
                                                      });
                                              },
                                              enabled: _hasSelectedTargetBranch,
                                              label: Text('Target Product'),
                                              autovalidateMode:
                                                  AutovalidateMode.onUnfocus,
                                              validator: (value) {
                                                if (_productController.value ==
                                                    null) {
                                                  return 'Please select a product to update';
                                                }
                                                final hasInventory = inventories
                                                    .any(
                                                      (element) =>
                                                          (element.productId ==
                                                              _productController
                                                                  .value
                                                                  ?.id &&
                                                          _branchController
                                                                  .value!
                                                                  .id ==
                                                              element
                                                                  .locationId),
                                                    );

                                                if (!hasInventory) {
                                                  return 'This location does not have stock for this product';
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField(
                                              control:
                                                  FTextFieldControl.managed(
                                                    controller:
                                                        _qtyBeforeController,
                                                    onChange: (value) {
                                                      setState(() {});
                                                    },
                                                  ),
                                              enabled: false,
                                              label: Text('Qty Before'),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please select the target product.';
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField(
                                              control: FTextFieldControl.managed(
                                                controller:
                                                    _qtyChangeController,
                                                onChange: (value) {
                                                  if (double.tryParse(
                                                        value.text,
                                                      ) ==
                                                      null) {
                                                    return;
                                                  }
                                                  _qtyAfterController.text =
                                                      (double.parse(
                                                                _qtyBeforeController
                                                                    .text,
                                                              ) +
                                                              double.parse(
                                                                _qtyChangeController
                                                                    .text,
                                                              ))
                                                          .toString();
                                                },
                                              ),
                                              label: Text('Qty Change'),
                                              enabled:
                                                  double.tryParse(
                                                    _qtyBeforeController.text,
                                                  ) !=
                                                  null,
                                              hint: 'e.g. +3 or -2',
                                              description: Text(
                                                'This will be used for the footprint\'s calculations',
                                              ),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Invalid quantity change';
                                                }
                                                if (double.tryParse(value) ==
                                                    null) {
                                                  return 'Invalid quantity change';
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField(
                                              control:
                                                  FTextFieldControl.managed(
                                                    controller:
                                                        _qtyAfterController,
                                                  ),
                                              label: Text('Qty After'),
                                              enabled: false,
                                              autovalidateMode:
                                                  AutovalidateMode.always,
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please fill in the required field to proceed.';
                                                }
                                                if (double.parse(value) < 0) {
                                                  return 'Quantity after cannot be less than zero.';
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField.multiline(
                                              control:
                                                  FTextFieldControl.managed(
                                                    controller:
                                                        _notesController,
                                                    onChange: (value) {
                                                      setState(() {});
                                                    },
                                                  ),
                                              hint:
                                                  'e.g. Error during the opening of location c\'s stock.',
                                              label: Text('Notes'),
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Please enter the reason for the adjustment.';
                                                }
                                                return null;
                                              },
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
                                                      .companyFootprintNotifierProvider,
                                                );
                                              });
                                              context.pop();
                                            },
                                            child: Text('Cancel'),
                                          ),
                                          FButton(
                                            onPress: () async {
                                              if (_formKey.currentState!
                                                  .validate()) {
                                                ref
                                                        .read(
                                                          SharedResources
                                                              .threadActivityProvider
                                                              .notifier,
                                                        )
                                                        .state =
                                                    true;
                                                try {
                                                  final currentUser = await ref
                                                      .read(
                                                        SharedResources
                                                            .profileRepositoryProvider,
                                                      )
                                                      .getCurrentProfile();
                                                  final newFootprint =
                                                      ProductFootprint(
                                                        id: _adjustmentId,
                                                        actorId:
                                                            currentUser!.id,
                                                        companyId: currentUser
                                                            .companyId!,
                                                        createdAt:
                                                            DateTime.now(),
                                                        locationId:
                                                            _branchController
                                                                .value!
                                                                .id,
                                                        operationType:
                                                            'ADJUSTMENT',
                                                        productId:
                                                            _productController
                                                                .value!
                                                                .id,
                                                        quantityAfter:
                                                            double.parse(
                                                              _qtyAfterController
                                                                  .text,
                                                            ),
                                                        quantityBefore:
                                                            double.parse(
                                                              _qtyBeforeController
                                                                  .text,
                                                            ),
                                                        quantityChange:
                                                            double.parse(
                                                              _qtyChangeController
                                                                  .text,
                                                            ),
                                                        notes: _notesController
                                                            .text,
                                                      );
                                                  await ref
                                                      .read(
                                                        SharedResources
                                                            .footprintRepositoryProvider,
                                                      )
                                                      .adjustStock(
                                                        newFootprint,
                                                      );
                                                  setState(() {
                                                    ref.invalidate(
                                                      SharedResources
                                                          .companyFootprintNotifierProvider,
                                                    );
                                                  });
                                                  if (context.mounted) {
                                                    context.pop();
                                                  }
                                                } catch (e) {
                                                  if (context.mounted) {
                                                    showFToast(
                                                      context: context,
                                                      title: Text(
                                                        'Adjustment Error',
                                                      ),
                                                      description: Text(
                                                        'Error message: $e',
                                                      ),
                                                    );
                                                  }
                                                  debugPrint(
                                                    'Error occurred while trying to adjsut stock quantity: $e',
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
                                            child: Text('Confirm'),
                                          ),
                                        ],
                                      ),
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
              ),
            ),
          ],
        ),
      ),
    );
  }
}
