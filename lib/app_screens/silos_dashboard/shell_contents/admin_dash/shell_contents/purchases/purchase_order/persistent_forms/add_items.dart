import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/printout/draft_notifier.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/purchases/purchased_items.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:uuid/uuid.dart';

class AddOrderedItemsSheet extends ConsumerStatefulWidget {
  final FLayout side;
  final List<Product> products;
  final PurchaseOrder purchase;
  final OrderDraftNotifier draftNotifier;

  const AddOrderedItemsSheet({
    super.key,
    required this.side,
    required this.products,
    required this.purchase,
    required this.draftNotifier,
  });

  @override
  ConsumerState<AddOrderedItemsSheet> createState() => _AddItemsSheetState();
}

class _AddItemsSheetState extends ConsumerState<AddOrderedItemsSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<Product> _productController =
      FSelectController<Product>();
  final TextEditingController _qtyOrderedController = TextEditingController();
  final TextEditingController _expectedUnitCostController =
      TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final _soldItemId = Uuid().v4();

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
                    onChange: (value) {
                      if (value != null) {
                        setState(() {
                          _descriptionController.text = value.description ?? '';
                        });
                      }
                    },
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

                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _qtyOrderedController,
                  ),
                  label: Text(
                    'Quantity (${_productController.value?.unitOfMeasurement ?? 'PIECE(S)'})',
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
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _expectedUnitCostController,
                  ),
                  label: Text('Expected Unit Cost Price'),
                  hint: 'Cost price per unit e.g 70,000',
                  autovalidateMode: AutovalidateMode.onUnfocus,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a valid cost price per unit';
                    }
                    if (double.tryParse(value.replaceAll(',', '')) == null) {
                      return 'Please enter a valid price';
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

                            // Check if user and company data actually exist
                            if (currentUser?.companyId == null) {
                              if (context.mounted) {
                                showFToast(
                                  context: context,
                                  title: const Text('Profile Error'),
                                  description: const Text(
                                    'Could not retrieve company information. Please try again.',
                                  ),
                                );
                              }
                              return;
                            }

                            // Ensure a product is actually selected
                            final selectedProduct = _productController.value;
                            if (selectedProduct == null) return;

                            final newOrderItem = PurchaseOrderItem(
                              id: _soldItemId,
                              headerId: widget.purchase.id,
                              companyId: currentUser!
                                  .companyId!, // Safe now because of the check above
                              productId: selectedProduct.id,
                              qtyOrdered: double.parse(
                                _qtyOrderedController.text,
                              ),
                              unitCostAtOrder: double.parse(
                                _expectedUnitCostController.text.replaceAll(
                                  ',',
                                  '',
                                ),
                              ),
                            );

                            setState(() {
                              widget.draftNotifier.draft.orderedItems.add(
                                newOrderItem,
                              );
                              widget.draftNotifier.draft.purchase.items.add(
                                newOrderItem,
                              );
                              widget.draftNotifier.notifyListeningWidgets();
                            });

                            if (context.mounted) Navigator.of(context).pop();
                          } catch (e) {
                            // Catching parsing errors (like if double.parse fails)
                            debugPrint('Error: $e');
                          }
                        }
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
