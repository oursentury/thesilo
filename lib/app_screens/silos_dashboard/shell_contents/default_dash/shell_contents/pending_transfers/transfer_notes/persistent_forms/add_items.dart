import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/printout/draft_notifier.dart';
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/transfers/transfer_models/pending_transfer_model.dart';
import 'package:thesilo/data_services/transfers/transferred_item.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:uuid/uuid.dart';

class AddItemsSheet extends ConsumerStatefulWidget {
  final FLayout side;
  final List<Product> products;
  final List<InventoryItem> inventoryItems;
  final PendingTransfer transfer;
  final TransferNoteDraftNotifier draftNotifier;

  const AddItemsSheet({
    super.key,
    required this.side,
    required this.products,
    required this.inventoryItems,
    required this.transfer,
    required this.draftNotifier,
  });

  @override
  ConsumerState<AddItemsSheet> createState() => _AddItemsSheetState();
}

class _AddItemsSheetState extends ConsumerState<AddItemsSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<Product> _productController =
      FSelectController<Product>();
  final TextEditingController _quantityController = TextEditingController();
  final FSelectController<ItemStatus> _statusController =
      FSelectController<ItemStatus>();
  final _transferredItemId = Uuid().v4();

  @override
  Widget build(BuildContext context) {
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
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 400,
                child: FSelect<Product>.search(
                  items: {
                    for (final product in widget.products)
                      '${product.name} (SKU: ${product.skuBase})': product,
                  },
                  control: FSelectControl.managed(
                    controller: _productController,
                  ),
                  filter: (s) {
                    return s.isEmpty
                        ? widget.products
                        : widget.products.where((product) {
                            return product.name.toLowerCase().contains(
                                  s.toLowerCase(),
                                ) ||
                                product.skuBase.toLowerCase().contains(
                                  s.toLowerCase(),
                                );
                          });
                  },
                  label: Text('Product'),
                  autovalidateMode: AutovalidateMode.onUnfocus,
                  validator: (value) {
                    if (_productController.value == null) {
                      return 'Please select a product to begin';
                    }
                    // Check if ANY item in the inventory matches the selected product ID
                    final hasInventory = widget.inventoryItems.any(
                      (element) =>
                          element.productId == _productController.value?.id,
                    );

                    if (!hasInventory) {
                      return 'Please select a product with stock in inventory';
                    }

                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 400,
                child: FSelect<ItemStatus>(
                  control: FSelectControl.managed(
                    controller: _statusController,
                  ),
                  label: Text('Item(S) Status'),
                  items: {
                    'NOT FAULTY': ItemStatus.notFaulty,
                    'FAULTY': ItemStatus.faulty,
                  },
                  validator: (value) {
                    if (value != null) {
                      return null;
                    }
                    return 'Please select an item status';
                  },
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _quantityController,
                  ),
                  label: Text(
                    'Quantity Transferred(${_productController.value?.unitOfMeasurement ?? 'PIECE(S)'})',
                  ),
                  hint: 'e.g 10',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a valid number';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Please enter a valid number';
                    }
                    if (double.parse(value) <= 0) {
                      return 'Please enter a valid number greater than zero';
                    }
                    return null;
                  },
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
                        Navigator.of(context).pop();
                      },
                      child: Text('Cancel'),
                    ),
                    FButton(
                      onPress: () async {
                        if (_formKey.currentState!.validate()) {
                          try {
                            final currentUser = await ref
                                .read(SharedResources.profileRepositoryProvider)
                                .getCurrentProfile();

                            // 1. Safe Check: Ensure user is logged in/available
                            if (currentUser == null ||
                                currentUser.companyId == null) {
                              if (context.mounted) {
                                showFToast(
                                  context: context,
                                  title: const Text('Error'),
                                  description: const Text(
                                    'User profile or Company ID not found.',
                                  ),
                                );
                              }
                              return;
                            }

                            final newTransferredItem = TransferredItem(
                              id: _transferredItemId,
                              transferId: widget.transfer.id,
                              companyId: currentUser
                                  .companyId!, // This is now safe because we checked above
                              productId: _productController.value!.id,
                              itemStatus: _statusController.value!.label,
                              quantity: double.parse(_quantityController.text),
                            );
                            setState(() {
                              widget.draftNotifier.draft.transferredItems.add(
                                newTransferredItem,
                              );
                              widget.draftNotifier.notifyListeningWidgets();
                            });
                            debugPrint(
                              widget.draftNotifier.draft.transferredItems.length
                                  .toString(),
                            );
                            context.mounted
                                ? Navigator.of(context).pop()
                                : null;
                          } catch (e) {
                            context.mounted
                                ? showFToast(
                                    context: context,
                                    title: Text('Insert Error'),
                                    description: Text('Error message: $e'),
                                  )
                                : null;
                            debugPrint(
                              'Error occurred while trying to add item: $e',
                            );
                          }
                        }
                        return;
                      },
                      child: Text('Add'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
