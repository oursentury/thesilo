import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/return_inward/persistent_forms/add_item.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/return_inward/persistent_forms/helper/placeholder.dart';
import 'package:thesilo/data_services/product_sales/sale_header/sale_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/return_inward/return_inward_model.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:uuid/uuid.dart';

class ReturnInwardSheet extends ConsumerStatefulWidget {
  final FLayout side;
  final List<Sale> sales;

  const ReturnInwardSheet({super.key, required this.side, required this.sales});

  @override
  ConsumerState<ReturnInwardSheet> createState() => _ReturnInwardSheetState();
}

class _ReturnInwardSheetState extends ConsumerState<ReturnInwardSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<ReturnClass> _returnClassController =
      FSelectController<ReturnClass>();
  final FSelectController<Sale> _salePOSTSController = FSelectController<Sale>();
  final FAutocompleteController _salePRESController = FAutocompleteController();
  TextEditingController? _returnNumberController;
  final TextEditingController _totalAmountRefundedController =
      TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final _returnId = Uuid().v4();
  final returnNumber = Miscellaneous.generateReturnNumber();

  @override
  void initState() {
    super.initState();
    _returnNumberController = TextEditingController(text: returnNumber);
    Future.microtask(() {
      ref
          .read(ReturnHelper.placeHolderReturn.notifier)
          .update((state) => state.copyWith(id: _returnId));
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    return productsAsync.when(
      error: (error, stack) =>
          Center(child: Text('Products retrieval Error: $error')),
      loading: () => const LockedThread(),
      data: (products) {
        return Form(
          key: _formKey,
          child: Container(
            height: double.infinity,
            width: 800,
            decoration: BoxDecoration(
              color: context.theme.colors.background,
              border: widget.side == FLayout.rtl
                  ? Border.symmetric(
                      horizontal: BorderSide(
                        color: context.theme.colors.border,
                      ),
                    )
                  : Border.symmetric(
                      vertical: BorderSide(color: context.theme.colors.border),
                    ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
              child: SingleChildScrollView(
                child: Column(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 400,
                      child: FSelect<ReturnClass>(
                        label: Text('Return Class'),
                        items: {
                          'PRE-SILO': ReturnClass.preSilo,
                          'POST-SILO': ReturnClass.postSilo,
                        },
                        control: FSelectControl.managed(
                          controller: _returnClassController,
                          onChange: (value) {
                            setState(() {});
                          },
                        ),
                        validator: (value) {
                          return value == null
                              ? 'Please select a return class to continue'
                              : null;
                        },
                        autovalidateMode: AutovalidateMode.always,
                      ),
                    ),
                    if (_returnClassController.value == ReturnClass.postSilo ||
                        _returnClassController.value == null)
                      SizedBox(
                        width: 400,
                        child: FSelect<Sale>.search(
                          items: {
                            for (final sale in widget.sales)
                              sale.invoiceNumber: sale,
                          },
                          control: FSelectControl.managed(
                            controller: _salePOSTSController,
                            onChange: (value) {
                              setState(() {
                                _customerNameController.value =
                                    TextEditingValue(
                                      text: value?.customerNameSnapshot ?? '',
                                    );
                              });
                            },
                          ),
                          filter: (s) {
                            return s.isEmpty
                                ? widget.sales
                                : widget.sales.where((sale) {
                                    return sale.invoiceNumber
                                        .toString()
                                        .toLowerCase()
                                        .startsWith(s.toLowerCase());
                                  });
                          },
                          label: Text('Referenced Invoice'),
                          autovalidateMode: AutovalidateMode.onUnfocus,
                          validator: (value) {
                            if (_salePOSTSController.value == null &&
                                _returnClassController.value ==
                                    ReturnClass.postSilo) {
                              return 'Please enter a valid invoice number or select "PRE-SILO" return class for invoices predating use of the system';
                            }
                            return null;
                          },
                          description: Text(
                            'To use invoices that predate the use of this system, select "PRE-SILO" from return class options',
                          ),
                        ),
                      ),
                    if (_returnClassController.value == ReturnClass.preSilo)
                      SizedBox(
                        width: 400,
                        child: FAutocomplete.builder(
                          contentBuilder: (context, query, values) => [
                            for (final invoice in widget.sales)
                              FAutocompleteItem(
                                value: invoice.invoiceNumber.toString(),
                              ),
                          ],
                          control: FAutocompleteControl.managed(
                            controller: _salePRESController,
                            onChange: (value) {
                              setState(() {
                                _customerNameController
                                    .value = TextEditingValue(
                                  text: widget.sales
                                      .firstWhere(
                                        (sale) =>
                                            sale.invoiceNumber == value.text,
                                      )
                                      .customerNameSnapshot,
                                );
                              });
                            },
                          ),
                          filter: (s) {
                            final invoiceNumbers = widget.sales
                                .map((sale) => sale.invoiceNumber.toString())
                                .toList();
                            return invoiceNumbers.where(
                              (invoiceNumber) => invoiceNumber
                                  .toLowerCase()
                                  .startsWith(s.toLowerCase()),
                            );
                          },
                          label: Text('Referenced Invoice'),
                          autovalidateMode: AutovalidateMode.onUnfocus,
                          validator: (value) {
                            if (_salePRESController.value.text.isEmpty &&
                                _returnClassController.value ==
                                    ReturnClass.postSilo) {
                              return 'Please enter a valid invoice number or select "PRE-SILO" return class for invoices predating use of the system';
                            }
                            return null;
                          },
                          description: Text(
                            'To use invoices that predate the use of this system, select "PRE-SILO" from return class options',
                          ),
                        ),
                      ),
                    SizedBox(
                      width: 400,
                      child: FTextFormField(
                        control: FTextFieldControl.managed(
                          controller: _customerNameController,
                        ),
                        label: Text('Customer Name'),
                        hint: 'e.g. John Doe',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a valid customer name';
                          }
                          return null;
                        },
                        autovalidateMode: AutovalidateMode.onUnfocus,
                      ),
                    ),
                    SizedBox(
                      width: 400,
                      child: FTextFormField(
                        control: FTextFieldControl.managed(
                          controller: _returnNumberController,
                        ),
                        label: Text('Return Number'),
                        enabled: false,
                      ),
                    ),
                    SizedBox(
                      width: 400,
                      child: FTextFormField(
                        control: FTextFieldControl.managed(
                          controller: _totalAmountRefundedController,
                        ),
                        label: Text('Total Amount Refunded'),
                        hint: 'Total amount refunded e.g 70,000',
                        autovalidateMode: AutovalidateMode.onUnfocus,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter a valid amount';
                          }
                          if (double.tryParse(value.replaceAll(',', '')) ==
                              null) {
                            return 'Please enter a valid amount';
                          }
                          if (_salePOSTSController.value != null &&
                              double.parse(value.replaceAll(',', '')) >
                                  _salePOSTSController.value!.grandTotal) {
                            return 'Total amount refunded cannot be greater than the grand total';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(width: 400, child: FDivider()),
                    SizedBox(
                      width: 400,
                      child: FButton(
                        variant: .outline,
                        onPress: () async {
                          return _salePOSTSController.value != null || _salePRESController.value.text.isNotEmpty
                              ? await showFSheet(
                                  side: FLayout.rtl,
                                  context: context,
                                  builder: (context) {
                                    return AddReturnItemsSheet(
                                      side: FLayout.rtl,
                                      returnInward: ref
                                          .read(
                                            ReturnHelper
                                                .placeHolderReturn
                                                .notifier,
                                          )
                                          .state,
                                      soldItems: _salePOSTSController.value != null ? widget.sales
                                          .firstWhere(
                                            (sale) =>
                                                sale.id ==
                                                _salePOSTSController.value!.id,
                                          )
                                          .items : [],
                                    );
                                  },
                                )
                              : null;
                        },
                        child: Text(
                          'Add Returned Item',
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 400,
                      child: FButton(
                        variant: .outline,
                        onPress: () async {
                          return ref
                                      .read(
                                        ReturnHelper.placeHolderReturn.notifier,
                                      )
                                      .state
                                      .items !=
                                  []
                              ? await showFDialog(
                                  context: context,
                                  builder: (context, style, animation) => FDialog(
                                    style: style,
                                    animation: animation,
                                    title: const Text('Returned Items'),
                                    // Change this in your FDialog body:
                                    body: Consumer(
                                      // Use a Consumer here to make the dialog reactive
                                      builder: (context, ref, child) {
                                        final currentItems = ref
                                            .watch(
                                              ReturnHelper.placeHolderReturn,
                                            )
                                            .items;

                                        return FItemGroup(
                                          children: [
                                            for (var item in currentItems)
                                              FItem(
                                                title: Text(products.firstWhere((p) => p.id == item.productId, orElse: () => Product.empty()).name),
                                                subtitle: const Text(
                                                  'Click to remove',
                                                ),
                                                onPress: () {
                                                  // Properly update the state so the UI refreshes
                                                  ref
                                                      .read(
                                                        ReturnHelper
                                                            .placeHolderReturn
                                                            .notifier,
                                                      )
                                                      .update((state) {
                                                        return state.copyWith(
                                                          items: state.items
                                                              .where(
                                                                (i) =>
                                                                    i.id !=
                                                                    item.id,
                                                              )
                                                              .toList(),
                                                        );
                                                      });
                                                },
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                    actions: [
                                      FButton(
                                        variant: .outline,
                                        child: const Text('Go back'),
                                        onPress: () =>
                                            Navigator.of(context).pop(),
                                      ),
                                    ],
                                  ),
                                )
                              : null;
                        },
                        child: Text(
                          'View Returned Items',
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                          ),
                        ),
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
                              if (!_formKey.currentState!.validate()) {
                                return;
                              }
                              ref
                                      .read(
                                        SharedResources
                                            .threadActivityProvider
                                            .notifier,
                                      )
                                      .state =
                                  true;
                              if (ref
                                  .read(ReturnHelper.placeHolderReturn.notifier)
                                  .state
                                  .items
                                  .isNotEmpty) {
                                try {
                                  final currentUser = await ref
                                      .read(
                                        SharedResources
                                            .profileRepositoryProvider,
                                      )
                                      .getCurrentProfile();
                                  final newReturn = ReturnInward(
                                    id: _returnId,
                                    companyId: currentUser!.companyId!,
                                    customerName: _customerNameController.text,
                                    items: ref
                                        .read(
                                          ReturnHelper
                                              .placeHolderReturn
                                              .notifier,
                                        )
                                        .state
                                        .items,
                                    returnClass:
                                        _returnClassController.value!.value,
                                    locationId:
                                        SharedResources.managerLocation!.id,
                                    originalOrderId:
                                        _salePRESController.text.isEmpty
                                        ? _salePOSTSController.value!.id
                                        : _salePRESController.text,
                                    returnNumber: _returnNumberController!.text,
                                    totalRefundAmount:
                                        _totalAmountRefundedController
                                            .text
                                            .isEmpty
                                        ? 0.0
                                        : double.parse(
                                            _totalAmountRefundedController.text,
                                          ),
                                    createdAt: DateTime.now(),
                                  );
                                  await ref
                                      .read(
                                        SharedResources
                                            .returnInwardRepositoryProvider,
                                      )
                                      .createReturn(newReturn);
                                  context.mounted
                                      ? Navigator.of(context).pop()
                                      : null;
                                  ref.invalidate(
                                    SharedResources
                                        .returnInwardRepositoryProvider,
                                  );
                                } catch (e) {
                                  context.mounted
                                      ? showFToast(
                                          context: context,
                                          title: Text('Insert Error'),
                                          description: Text(
                                            'Error message: $e',
                                          ),
                                        )
                                      : null;
                                  debugPrint(
                                    'Error occurred while trying to process return: $e',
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
                              return;
                            },
                            child: Text('Finalize'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
