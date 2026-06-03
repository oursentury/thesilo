import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/return_inward/persistent_forms/helper/placeholder.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/return_outward/persistent_forms/add_item.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/return_outward/persistent_forms/helper/placeholder.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/return_inward/return_inward_model.dart';
import 'package:thesilo/data_services/return_outward/return_outward_model.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:uuid/uuid.dart';

class ReturnOutwardSheet extends ConsumerStatefulWidget {
  final FLayout side;
  final List<PurchaseOrder> purchases;

  const ReturnOutwardSheet({
    super.key,
    required this.side,
    required this.purchases,
  });

  @override
  ConsumerState<ReturnOutwardSheet> createState() => _ReturnInwardSheetState();
}

class _ReturnInwardSheetState extends ConsumerState<ReturnOutwardSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<Location> _locationController =
      FSelectController();
  final FSelectController<ReturnClass> _returnClassController =
      FSelectController<ReturnClass>();
  final FSelectController<PurchaseOrder> _purchasePSTSController =
      FSelectController<PurchaseOrder>();
  final FAutocompleteController _purchasePRESController =
      FAutocompleteController();
  TextEditingController? _returnNumberController;
  final TextEditingController _totalDebitAmountController =
      TextEditingController();
  final TextEditingController _supplierNameController = TextEditingController();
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
  void dispose() {
    _returnClassController.dispose();
    _purchasePSTSController.dispose();
    _purchasePRESController.dispose();
    _returnNumberController?.dispose();
    _locationController.dispose();
    _totalDebitAmountController.dispose();
    _supplierNameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final suppliersAsync = ref.watch(SharedResources.suppliersNotifierProvider);
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    return locationsAsync.when(
      error: (error, stack) =>
          Center(child: Text('Locations retrieval Error: $error')),
      loading: () => const LockedThread(),
      data: (locations) {
        return suppliersAsync.when(
          error: (error, stack) =>
              Center(child: Text('Suppliers retrieval Error: $error')),
          loading: () => const LockedThread(),
          data: (suppliers) {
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
                          vertical: BorderSide(
                            color: context.theme.colors.border,
                          ),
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
                          child: FSelect<Location>.search(
                            popoverControl: FPopoverControl.managed(),
                            control: FSelectControl.managed(
                              controller: _locationController,
                            ),
                            label: Text('Affected Location'),
                            hint: 'Select a location',
                            filter: (query) => query.isEmpty
                                ? locations
                                : locations.where(
                                    (s) => s.name.toLowerCase().startsWith(
                                      query.toLowerCase(),
                                    ),
                                  ),

                            items: {
                              for (final location in locations)
                                location.name: location,
                            },
                          ),
                        ),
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
                        if (_returnClassController.value ==
                                ReturnClass.postSilo ||
                            _returnClassController.value == null)
                          SizedBox(
                            width: 400,
                            child: FSelect<PurchaseOrder>.search(
                              items: {
                                for (final p in widget.purchases.where(
                                  (p) => p.invoiceNumber != null,
                                ))
                                  // Use a unique key like the ID, but keep the invoice as the label logic
                                  '${p.invoiceNumber}::${p.orderNumber}': p,
                              },
                              control: FSelectControl.managed(
                                controller: _purchasePSTSController,
                                onChange: (value) {
                                  if (value != null) {
                                    setState(() {
                                      _supplierNameController.value =
                                          TextEditingValue(
                                          text: suppliers.firstWhere((s) => s.id == value.supplierId).name);
                                    });
                                  }
                                },
                              ),
                              filter: (query) {
                                final baseList = widget.purchases.where(
                                  (p) => p.invoiceNumber != null,
                                );

                                if (query.isEmpty) return baseList;

                                final lowercaseQuery = query.toLowerCase();
                                return baseList.where(
                                  (p) => p.invoiceNumber!
                                      .toLowerCase()
                                      .contains(lowercaseQuery),
                                );
                              },
                              label: Text('Referenced Invoice'),
                              autovalidateMode: AutovalidateMode.onUnfocus,
                              validator: (value) {
                                if (_purchasePSTSController.value == null &&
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
                                for (final invoice in widget.purchases.where(
                                  (p) => p.invoiceNumber != null,
                                ))
                                  FAutocompleteItem(
                                    value: invoice.invoiceNumber.toString(),
                                  ),
                              ],
                              control: FAutocompleteControl.managed(
                                controller: _purchasePRESController,
                              ),
                              filter: (s) {
                                final invoiceNumbers = widget.purchases
                                    .where((p) => p.invoiceNumber != null)
                                    .map(
                                      (sale) => sale.invoiceNumber.toString(),
                                    )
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
                                if (_purchasePRESController
                                        .value
                                        .text
                                        .isEmpty &&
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
                              controller: _supplierNameController,
                            ),
                            label: Text('Supplier Name'),
                            hint: 'e.g. PZ Limited',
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
                              controller: _totalDebitAmountController,
                            ),
                            label: Text('Total Debit Amount'),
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
                              return _purchasePSTSController.value != null
                                  ? await showFSheet(
                                      side: FLayout.rtl,
                                      context: context,
                                      builder: (context) {
                                        return AddReturnOutwardsItemsSheet(
                                          locationId: _locationController.value!.id,
                                          side: FLayout.rtl,
                                          returnOutward: ref
                                              .read(
                                                ReturnOutwardHelper
                                                    .placeHolderReturn
                                                    .notifier,
                                              )
                                              .state,
                                          purchasedItems: widget.purchases
                                              .firstWhere(
                                                (purchase) =>
                                                    purchase.id ==
                                                    _purchasePSTSController
                                                        .value!
                                                        .id,
                                                orElse: () =>
                                                    PurchaseOrder.empty(),
                                              )
                                              .items,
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
                                            ReturnHelper
                                                .placeHolderReturn
                                                .notifier,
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
                                                  ReturnHelper
                                                      .placeHolderReturn,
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
                                      .read(
                                        ReturnHelper.placeHolderReturn.notifier,
                                      )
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
                                      final newReturn = ReturnOutward(
                                        status: "COMPLETED",
                                        originalPoId: _purchasePSTSController.value?.id,
                                        totalDebitAmount:
                                        _totalDebitAmountController
                                          .text
                                          .isEmpty
                                      ? 0.0
                                      : double.parse(
                                          _totalDebitAmountController
                                              .text,
                                        ),
                                        id: _returnId,
                                        companyId: currentUser!.companyId!,
                                        supplierName:
                                            _supplierNameController.text,
                                       supplierId: _purchasePSTSController.value!.id,
                                        items: ref
                                            .read(
                                              ReturnOutwardHelper
                                                  .placeHolderReturn
                                                  .notifier,
                                            )
                                            .state
                                            .items,
                                        locationId:
                                            _locationController.value!.id,
                                        returnNumber:
                                            _returnNumberController!.text,
                                        createdAt: DateTime.now(),
                                      );
                                      await ref
                                          .read(
                                            SharedResources
                                                .returnOutwardRepositoryProvider,
                                          )
                                          .createReturnOutward(newReturn);
                                      context.mounted
                                          ? Navigator.of(context).pop()
                                          : null;
                                      ref.invalidate(
                                        SharedResources
                                            .returnOutwardRepositoryProvider,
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
            );});
          },
        );
      },
    );
  }
}
