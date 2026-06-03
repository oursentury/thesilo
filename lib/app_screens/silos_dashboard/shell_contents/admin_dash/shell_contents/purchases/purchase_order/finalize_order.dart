import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/printout/draft_notifier.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/purchases/purchased_items.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class FinalizeOrder extends ConsumerStatefulWidget {
  final PurchaseOrder purchase;
  const FinalizeOrder({super.key, required this.purchase});

  @override
  ConsumerState<FinalizeOrder> createState() => _FinalizeOrderState();
}

class _FinalizeOrderState extends ConsumerState<FinalizeOrder> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final FSelectController<POStatus> _poStatusController;
  late final TextEditingController _purchaseOrderNumberController;
  final TextEditingController _actualUnitCostController =
      TextEditingController();
  final TextEditingController _qtyReceivedController = TextEditingController();
  final TextEditingController _inputTaxRateController = TextEditingController();
  final TextEditingController _invoiceNumberController =
      TextEditingController();
  late final TextEditingController _orderNoteController;
  late PurchaseOrder purchaseTracer;
  late List<PurchaseOrderItem> purchaseItems;

  @override
  void initState() {
    super.initState();
    _poStatusController = FSelectController<POStatus>(
      value: widget.purchase.status,
    );
    _purchaseOrderNumberController = TextEditingController(
      text: widget.purchase.orderNumber,
    );
    _orderNoteController = TextEditingController(text: widget.purchase.notes);
    purchaseTracer = widget.purchase;
    purchaseItems = widget.purchase.items;
  }

  @override
  Widget build(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    final suppliersAsync = ref.watch(SharedResources.suppliersNotifierProvider);
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final orderDraft = ref.watch(orderDraftNotifier);

    return productsAsync.when(
      loading: () => const LockedThread(),
      error: (error, stackTrace) => Center(child: Text(error.toString())),
      data: (products) {
        return suppliersAsync.when(
          error: (error, stack) =>
              Center(child: Text('Supplier retrieval Error: $error')),
          loading: () => const LockedThread(),
          data: (suppliers) {
            return locationsAsync.when(
              error: (error, stack) =>
                  Center(child: Text('Locations retrieval Error: $error')),
              loading: () => const LockedThread(),
              data: (locations) {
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
                                  child: const Text('Purchase Orders'),
                                ),
                                FBreadcrumbItem(
                                  onPress: null,
                                  child: Text(widget.purchase.orderNumber),
                                ),
                                FBreadcrumbItem(
                                  current: true,
                                  onPress: null,
                                  child: Text('Finalize Order', style: context.theme.typography.sm
                                      .copyWith(
                                        color: context.theme
                                            .extension<Accent>()
                                            .color,
                                        fontWeight: FontWeight.w500,
                                      ),),
                                ),
                              ],
                            ),
                            const Expanded(child: SizedBox()),
                            FButton.icon(
                              onPress: () {
                                setState(() {
                                  ref.invalidate(
                                    SharedResources.purchasesNotifierProvider,
                                  );
                                  orderDraft.clearDraft();
                                });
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
                                      border: Border(
                                        left: BorderSide(
                                          color: context.theme.colors.border,
                                        ),
                                        right: BorderSide(
                                          color: context.theme.colors.border,
                                        ),
                                      ),
                                      //color: context.theme.colors.border,
                                    ),
                                    child: InteractiveDataTable<PurchaseOrderItem>(
                                      actionsBuilder: (item) => FPopoverMenu(
                                        control: FPopoverControl.managed(),
                                        menu: [
                                          FItemGroup(
                                            children: [
                                              FItem(
                                                title: Text('Update Data'),
                                                onPress: () => showFDialog(
                                                  context: context,
                                                  builder: (context, style, animation) => FDialog(
                                                    style: style,
                                                    animation: animation,
                                                    direction: .vertical,
                                                    title: const Text(
                                                      'Update Item Data',
                                                    ),
                                                    body: Form(
                                                      key: formKey,
                                                      child: SizedBox(
                                                        height: 300,
                                                        child: Column(
                                                          spacing: 20,
                                                          children: [
                                                            SizedBox(
                                                              height: 10,
                                                            ),
                                                            SizedBox(
                                                              width: 400,
                                                              child: FTextFormField(
                                                                control: FTextFieldControl.managed(
                                                                  controller:
                                                                      _qtyReceivedController,
                                                                ),
                                                                label: Text(
                                                                  'Quantity (${products.firstWhere((element) => element.id == item.productId, orElse: () => Product.empty()).unitOfMeasurement})',
                                                                ),
                                                                hint:
                                                                    'Actual physical amount received e.g 10',
                                                                validator: (value) {
                                                                  if (value ==
                                                                          null ||
                                                                      value
                                                                          .isEmpty) {
                                                                    return 'Please enter a valid number';
                                                                  }
                                                                  if (double.tryParse(
                                                                        value,
                                                                      ) ==
                                                                      null) {
                                                                    return 'Please enter a valid number';
                                                                  }
                                                                  if (double.parse(
                                                                        value,
                                                                      ) <
                                                                      0) {
                                                                    return 'Please enter a valid number not less than zero';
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
                                                                      _actualUnitCostController,
                                                                ),
                                                                label: Text(
                                                                  'Actual Unit Cost Price',
                                                                ),
                                                                hint:
                                                                    'Cost price per unit in supplied invoice e.g 70,000',
                                                                autovalidateMode:
                                                                    AutovalidateMode
                                                                        .onUnfocus,
                                                                validator: (value) {
                                                                  if (value ==
                                                                          null ||
                                                                      value
                                                                          .isEmpty) {
                                                                    return 'Please enter a valid cost price per unit';
                                                                  }
                                                                  if (double.tryParse(
                                                                        value.replaceAll(
                                                                          ',',
                                                                          '',
                                                                        ),
                                                                      ) ==
                                                                      null) {
                                                                    return 'Please enter a valid price';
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
                                                                      _inputTaxRateController,
                                                                ),
                                                                label: Text(
                                                                  'Input Tax Rate',
                                                                ),
                                                                hint:
                                                                    'e.g. 0.075 for 7.5%',
                                                                description: Text(
                                                                  'This is the tax rate on items purchased. Usually provided by the supplier in the invoice. If none is provided, set to 0.0.',
                                                                ),
                                                                validator: (value) {
                                                                  if (value ==
                                                                          null ||
                                                                      value
                                                                          .isEmpty) {
                                                                    return 'Tax rate is required, if none set to 0.0';
                                                                  }
                                                                  if (double.tryParse(
                                                                        value,
                                                                      ) ==
                                                                      null) {
                                                                    return 'Tax rate must be a valid number';
                                                                  }
                                                                  return null;
                                                                },
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    actions: [
                                                      FButton(
                                                        variant: .outline,
                                                        child: const Text(
                                                          'Cancel',
                                                        ),
                                                        onPress: () =>
                                                            Navigator.of(
                                                              context,
                                                            ).pop(),
                                                      ),
                                                      FButton(
                                                        child: const Text(
                                                          'Update',
                                                        ),
                                                        onPress: () {
                                                          final index =
                                                              purchaseItems
                                                                  .indexWhere(
                                                                    (
                                                                      selection,
                                                                    ) =>
                                                                        selection
                                                                            .id ==
                                                                        item.id,
                                                                  );
                                                          if (index == -1) {
                                                            return;
                                                          }
                                                          setState(() {
                                                            purchaseItems[index] = purchaseItems[index].copyWith(
                                                              unitCostAtReceipt:
                                                                  double.parse(
                                                                    _actualUnitCostController
                                                                        .text
                                                                        .replaceAll(
                                                                          ',',
                                                                          '',
                                                                        ),
                                                                  ),
                                                              qtyReceived: double.parse(
                                                                _qtyReceivedController
                                                                    .text
                                                                    .replaceAll(
                                                                      ',',
                                                                      '',
                                                                    ),
                                                              ),
                                                              inputTax: double.parse(
                                                                _inputTaxRateController
                                                                    .text
                                                                    .replaceAll(
                                                                      ',',
                                                                      '',
                                                                    ),
                                                              ),
                                                            );
                                                          });
                                                          Navigator.of(
                                                            context,
                                                          ).pop();
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        builder: (context, controller, child) =>
                                            FButton.icon(
                                              variant: .ghost,
                                              onPress: controller.toggle,
                                              child: const Icon(
                                                FIcons.ellipsis,
                                              ),
                                            ),
                                      ),
                                      items: purchaseItems,
                                      columns: [
                                        InteractiveTableColumn(
                                          title: 'SKU Base',
                                          builder: (l) => Text(
                                            products
                                                .firstWhere(
                                                  (product) =>
                                                      product.id == l.productId,
                                                )
                                                .skuBase,
                                            style: context.theme.typography.sm
                                                .copyWith(
                                                  color: context
                                                      .theme
                                                      .colors
                                                      .primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          flex: 2,
                                        ),
                                        InteractiveTableColumn(
                                          title: 'Qty Recieved',
                                          builder: (l) => Text(
                                            l.qtyReceived.toString(),
                                            style: context.theme.typography.sm
                                                .copyWith(
                                                  color: context
                                                      .theme
                                                      .colors
                                                      .primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          flex: 2,
                                        ),
                                        InteractiveTableColumn(
                                          title: 'Actual Unit Cost',
                                          builder: (l) => Text(
                                            l.unitCostAtReceipt.toString(),
                                            style: context.theme.typography.sm
                                                .copyWith(
                                                  color: context
                                                      .theme
                                                      .colors
                                                      .primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          flex: 2,
                                        ),
                                        InteractiveTableColumn(
                                          title: 'Input Tax Rate',
                                          builder: (l) => Text(
                                            l.inputTax.toString(),
                                            style: context.theme.typography.sm
                                                .copyWith(
                                                  color: context
                                                      .theme
                                                      .colors
                                                      .primary,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                          ),
                                          flex: 2,
                                        ),
                                      ],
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
                                            child: FTextFormField(
                                              control: FTextFieldControl.managed(
                                                controller:
                                                    _purchaseOrderNumberController,
                                              ),
                                              hint: 'Auto-Generated',
                                              label: Text('Order Number'),
                                              enabled: false,
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FSelect<POStatus>.rich(
                                              control: FSelectControl.managed(
                                                controller: _poStatusController,
                                              ),
                                              label: Text('Order Status'),
                                              description: Text(
                                                'Change to "FINALIZED" for completed orders, or "CANCELLED" if the order was rejected [no changes will be made to target branch\'s inventory if cancelled].',
                                              ),
                                              validator: (value) {
                                                if (_poStatusController.value ==
                                                        null ||
                                                    _poStatusController.value ==
                                                        POStatus.pending) {
                                                  return 'Please select the order\'s final status. Note: cannot be pending';
                                                }
                                                return null;
                                              },
                                              format: (s) => s.value,
                                              children: [
                                                for (final type in [
                                                  POStatus.cancelled,
                                                  POStatus.finalized,
                                                ])
                                                  FSelectItem(
                                                    title: Text(type.value),
                                                    value: type,
                                                  ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField(
                                              control: FTextFieldControl.managed(
                                                controller:
                                                    _invoiceNumberController,
                                              ),
                                              hint: 'e.g. INV-12345-ABC',
                                              label: Text('Invoice Number'),
                                              description: Text(
                                                'This is the identification number of the invoice used by the supplier to track the order. It is important to ensure that the invoice number is accurate and matches the provided physical invoice.',
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField.multiline(
                                              control:
                                                  FTextFieldControl.managed(
                                                    controller:
                                                        _orderNoteController,
                                                  ),
                                              hint: 'Any additional notes...',
                                              label: Text('Additional Notes'),
                                              description: Text(
                                                'For administrative purposes.',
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
                                                      .salesNotifierProvider,
                                                );
                                                orderDraft.clearDraft();
                                              });
                                              context.pop();
                                            },
                                            child: Text('Cancel'),
                                          ),
                                          FButton(
                                            onPress: () async {
                                              if (_formKey.currentState!
                                                      .validate() &&
                                                  _poStatusController.value ==
                                                      POStatus.finalized) {
                                                ref
                                                        .read(
                                                          SharedResources
                                                              .threadActivityProvider
                                                              .notifier,
                                                        )
                                                        .state =
                                                    true;
                                                try {
                                                  final purchaseDraft =
                                                      FinalizedPurchaseOrder(
                                                        companyId: widget
                                                            .purchase
                                                            .companyId,
                                                        id: widget.purchase.id,
                                                        invoiceNumber:
                                                            _invoiceNumberController
                                                                .text,
                                                        orderNumber: widget
                                                            .purchase
                                                            .orderNumber,
                                                        orderedAt: widget
                                                            .purchase
                                                            .orderedAt,
                                                        receivedAt:
                                                            DateTime.now(),
                                                        supplierId: widget
                                                            .purchase
                                                            .supplierId,
                                                        targetLocationId: widget
                                                            .purchase
                                                            .targetLocationId,
                                                        notes:
                                                            _orderNoteController
                                                                .text,
                                                        status:
                                                            _poStatusController
                                                                .value!,
                                                        items: purchaseItems,
                                                      );
                                                  await ref
                                                      .read(
                                                        SharedResources
                                                            .purchaseRepositoryProvider,
                                                      )
                                                      .receiveAndFinalize(
                                                        purchaseDraft,
                                                      );
                                                  ref.invalidate(
                                                    SharedResources
                                                        .purchasesNotifierProvider,
                                                  );
                                                  if (context.mounted) {
                                                    context.pop();
                                                  }
                                                  return;
                                                } catch (e) {
                                                  if (context.mounted) {
                                                    showFToast(
                                                      context: context,
                                                      title: Text(
                                                        'Finalization Error',
                                                      ),
                                                      description: Text(
                                                        'Error message: $e',
                                                      ),
                                                    );
                                                  }
                                                  debugPrint(
                                                    'Error occurred while trying to finalize order: $e',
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
                                              if (_poStatusController.value ==
                                                  POStatus.cancelled) {
                                                ref
                                                        .read(
                                                          SharedResources
                                                              .threadActivityProvider
                                                              .notifier,
                                                        )
                                                        .state =
                                                    true;
                                                try {
                                                  await ref
                                                      .read(
                                                        SharedResources
                                                            .purchaseRepositoryProvider,
                                                      )
                                                      .cancelPurchaseOrder(
                                                        widget.purchase.id,
                                                      );
                                                  ref.invalidate(
                                                    SharedResources
                                                        .purchasesNotifierProvider,
                                                  );
                                                  if (context.mounted) {
                                                    context.pop();
                                                  }
                                                  return;
                                                } catch (e) {
                                                  if (context.mounted) {
                                                    showFToast(
                                                      context: context,
                                                      title: Text(
                                                        'Finalization Error',
                                                      ),
                                                      description: Text(
                                                        'Error message: $e',
                                                      ),
                                                    );
                                                  }
                                                  debugPrint(
                                                    'Error occurred while trying to finalize order: $e',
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
                                            child: Text('Finalize'),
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
              },
            );
          },
        );
      },
    );
  }
}
