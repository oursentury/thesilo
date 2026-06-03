import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/product_sales/printout/draft_notifier.dart';
import 'package:thesilo/data_services/inventory/inventory_model.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';
import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:uuid/uuid.dart';

class AddItemsSheet extends ConsumerStatefulWidget {
  final FLayout side;
  final List<Product> products;
  final List<InventoryItem> inventoryItems;
  final Sale sale;
  final InvoiceDraftNotifier draftNotifier;

  const AddItemsSheet({
    super.key,
    required this.side,
    required this.products,
    required this.inventoryItems,
    required this.sale,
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
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _outputTaxController = TextEditingController(
    text: (SharedResources.managerCompanySetting!.taxRate * 100).toString(),
  );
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
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _descriptionController,
                  ),
                  label: Text('Product Description'),
                  hint: 'e.g. Color: White, Size: XL',
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _quantityController,
                  ),
                  label: Text(
                    'Quantity Sold(${_productController.value?.unitOfMeasurement ?? 'PIECE(S)'})',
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
                    controller: _unitPriceController,
                  ),
                  label: Text('Unit Selling Price'),
                  hint: 'Selling price per unit e.g 70,000',
                  autovalidateMode: AutovalidateMode.onUnfocus,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a valid selling price per unit';
                    }
                    if (double.tryParse(value.replaceAll(',', '')) == null) {
                      return 'Please enter a valid price';
                    }
                    if (_productController.value != null &&
                        double.parse(value.replaceAll(',', '')) <=
                            _productController.value!.costPrice!) {
                      return 'Selling price cannot be less than or equal to cost price';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _discountController,
                  ),
                  label: Text('Discount Rate(%)'),
                  hint: 'Enter the discount rate e.g 7.5',
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _outputTaxController,
                  ),
                  enabled: false,
                  label: Text('Output Tax Rate'),
                  hint: 'e.g. 7.5',
                  description: Text(
                    'This is the tax rate set by the government on items sold.',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Tax rate is required, if none set to 0.0';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Tax rate must be a valid number';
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
                            final newSoldItem = SoldItem(
                              id: _soldItemId,
                              saleId: widget.sale.id,
                              companyId: currentUser!.companyId!,
                              productId: _productController.value!.id,
                              description: _descriptionController.text,
                              locationId: SharedResources.managerLocation!.id,
                              quantity: double.parse(_quantityController.text),
                              unitPrice: double.parse(
                                _unitPriceController.text.trim().replaceAll(
                                  ',',
                                  '',
                                ),
                              ),
                              discount: double.parse(_discountController.text),
                              taxRate:
                                  (double.parse(_outputTaxController.text) /
                                  100),
                            );
                            setState(() {
                              widget.draftNotifier.draft.soldItems.add(
                                newSoldItem,
                              );
                              widget.draftNotifier.notifyListeningWidgets();
                            });
                            debugPrint(
                              widget.draftNotifier.draft.soldItems.length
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
