import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/return_inward/persistent_forms/helper/placeholder.dart';
import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/return_inward/return_inward_model.dart';
import 'package:thesilo/data_services/return_inward/returned_item_model.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:uuid/uuid.dart';

class AddReturnItemsSheet extends ConsumerStatefulWidget {
  final FLayout side;
  final ReturnInward returnInward;
  final List<SoldItem> soldItems;

  const AddReturnItemsSheet({
    super.key,
    required this.side,
    required this.returnInward,
    required this.soldItems,
  });

  @override
  ConsumerState<AddReturnItemsSheet> createState() =>
      _AddReturnItemsSheetState();
}

class _AddReturnItemsSheetState extends ConsumerState<AddReturnItemsSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<SoldItem> _soldItemController = FSelectController<SoldItem>();
  final FSelectController<Product> _productController = FSelectController<Product>();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  final FSelectController<ItemStatus> _itemConditionController = FSelectController<ItemStatus>();

  // Move this inside the onPress or generate it there to ensure uniqueness
  // if the user adds multiple items without closing the sheet.

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);

    return productsAsync.when(
      loading: () => const LockedThread(),
      error: (error, stackTrace) => Center(child: Text('Error: $error')), // Interpolation
      data: (products) {

        debugPrint(widget.soldItems.isNotEmpty.toString());
        return Form(
          key: _formKey,
          child: Container(
            height: double.infinity,
            width: 800,
            decoration: BoxDecoration(
              color: context.theme.colors.background,
              border: widget.side == FLayout.rtl
                  ? Border.symmetric(
                      horizontal: BorderSide(color: context.theme.colors.border),
                    )
                  : Border.symmetric(
                      vertical: BorderSide(color: context.theme.colors.border),
                    ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: Column(
                spacing: 20,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // 1. Product Selection
                  if (widget.soldItems.isNotEmpty)
                  SizedBox(
                    width: 400,
                    child: FSelect<SoldItem>.search(
                      label: Text('Returned Model'),
                      items: Map.fromEntries(
                        widget.soldItems.map((soldItem) {
                          final product = products.firstWhere((p) => p.id == soldItem.productId, orElse: () => Product.empty());
                          return MapEntry('${product.name} (SKU: ${product.skuBase})', soldItem);
                        }),
                      ),
                      control: FSelectControl.managed(controller: _soldItemController),
                      filter: (query) {
                        if (query.isEmpty) return widget.soldItems;
                        return widget.soldItems.where((soldItem) {
                          final product = products.firstWhere((p) => p.id == soldItem.productId, orElse: () => Product.empty());
                          return product.skuBase.toLowerCase().contains(query.toLowerCase());
                        });
                      },
                      validator: (value) => value == null ? 'Please select an item' : null,
                    ),
                  ),

                  if (widget.soldItems.isEmpty)
                    SizedBox(
                      width: 400,
                      child: FSelect<Product>.search(
                        label: Text('Returned Model'),
                        items: Map.fromEntries(
                          products.map((product) {
                            return MapEntry('${product.name} (SKU: ${product.skuBase})', product);
                          }),
                        ),
                        control: FSelectControl.managed(controller: _productController),
                        filter: (query) {
                          if (query.isEmpty) return products;
                          return products.where((productFilter) {
                            return productFilter.name.toLowerCase().contains(query.toLowerCase());
                          });
                        },
                        validator: (value) => value == null ? 'Please select an item' : null,
                      ),
                    ),

                  // 2. Item Status
                  SizedBox(
                    width: 400,
                    child: FSelect<ItemStatus>(
                      control: FSelectControl.managed(controller: _itemConditionController),
                      label: const Text('Item(s) Status'),
                      items: {
                        'NOT FAULTY': ItemStatus.notFaulty,
                        'FAULTY': ItemStatus.faulty,
                      },
                      validator: (value) => value == null ? 'Please select an item status' : null,
                    ),
                  ),

                  // 3. Quantity (Using Interpolation for the UOM label)
                  SizedBox(
                    width: 400,
                    child: FTextFormField(
                      control: FTextFieldControl.managed(controller: _quantityController),
                      autovalidateMode: AutovalidateMode.onUnfocus,
                      label: Text('Quantity Returned (${
                        _soldItemController.value != null
                          ? products.firstWhere((p) => p.id == _soldItemController.value!.productId).unitOfMeasurement
                          : 'Units'
                      })'),
                      hint: 'e.g 10',
                      validator: (value) {
                        if (_soldItemController.value == null && _productController.value == null) return 'Select a product first';
                        final qty = double.tryParse(value ?? '');
                        if (qty == null || qty <= 0) return 'Enter a valid number greater than zero';

                        // Check against original sold quantity
                        if (_soldItemController.value != null && qty > _soldItemController.value!.quantity) {
                          return 'Cannot return more than quantity sold (${_soldItemController.value!.quantity})';
                        }
                        return null;
                      },
                    ),
                  ),

                  // 4. Reason
                  SizedBox(
                    width: 400,
                    child: FTextFormField(
                      control: FTextFieldControl.managed(controller: _reasonController),
                      label: const Text('Reason for Return'),
                      hint: 'e.g. Damaged during transit',
                      validator: (value) => (value == null || value.isEmpty) ? 'Please enter a reason' : null,
                    ),
                  ),

                  // Buttons

                  Container(
                    color: context.theme.colors.background,
                    width: 400,
                    height: 100,
                    child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 10,
                    children: [
                      FButton(
                        variant: .outline,
                        onPress: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                      FButton(
                        onPress: () async {
                          if (!_formKey.currentState!.validate()) return;

                          try {
                            final profileRepo = ref.read(SharedResources.profileRepositoryProvider);
                            final currentUser = await profileRepo.getCurrentProfile();
                            if (currentUser == null) throw 'User profile not found';
                            final productId = _soldItemController.value?.productId ?? _productController.value!.id;

                            final newItem = ReturnedItem(
                              id: const Uuid().v4(), // Generate unique ID per add action
                              returnId: widget.returnInward.id,
                              companyId: currentUser.companyId!,
                              productId: productId,
                              condition: _itemConditionController.value!.label,
                              locationId: SharedResources.managerLocation!.id,
                              quantity: double.parse(_quantityController.text),
                              reason: _reasonController.text,
                            );

                            // CORRECTED UPDATE LOGIC
                            // This specifically targets the Notifier to avoid the Subtype error
                            ref.read(ReturnHelper.placeHolderReturn.notifier).update(
                              (currentValue) => currentValue.copyWith(
                                items: [...currentValue.items, newItem],
                              ),
                            );

                            if (context.mounted) Navigator.of(context).pop();
                          } catch (e) {
                            if (context.mounted) {
                              showFToast(
                                context: context,
                                title: const Text('Insert Error'),
                                description: Text('Error: $e'), // Interpolation
                              );
                            }
                          }
                        },
                        child: const Text('Add'),
                      ),
                    ],
                  ),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
