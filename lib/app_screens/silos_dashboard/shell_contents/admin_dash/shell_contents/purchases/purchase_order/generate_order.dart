import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:printing/printing.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/printout/draft_notifier.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/printout/order_print.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/purchases/purchase_order/persistent_forms/add_items.dart';
import 'package:thesilo/data_services/companies/company_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/purchases/purchase_model.dart';
import 'package:thesilo/data_services/purchases/purchased_items.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/shared_notifiers.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

class GenerateOrder extends ConsumerStatefulWidget {
  const GenerateOrder({super.key});

  @override
  ConsumerState<GenerateOrder> createState() => _GenerateOrderState();
}

class _GenerateOrderState extends ConsumerState<GenerateOrder> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<POStatus> _poStatusController = FSelectController(
    value: POStatus.pending,
  );
  final FSelectController<Supplier> _supplierController = FSelectController();
  final FSelectController<Location> _targetLocationController =
      FSelectController();
  final TextEditingController _purchaseOrderNumberController =
      TextEditingController(text: Miscellaneous.generatePurchaseNumber());
  final TextEditingController _orderNoteController = TextEditingController();
  final FSelectController<PurchaseOrderItem> _orderedItemsController =
      FSelectController();
      final FDateFieldController _poDateController = FDateFieldController(
        date: DateTime.now().toUtc(),
        validator: (value) {
          if (value == null) {
            return 'Order date is required';
          }
          return null;
        },
      );
  final String _purchaseId = Uuid().v4();
  Company? _company;
  PurchaseOrder purchaseTracer = PurchaseOrder.empty();
  bool _isGenerating = false;

  @override
  void dispose() {
    _purchaseOrderNumberController.dispose();
    _orderNoteController.dispose();
    _poStatusController.dispose();
    _supplierController.dispose();
    _targetLocationController.dispose();
    _orderedItemsController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    purchaseTracer = purchaseTracer.copyWith(
      id: _purchaseId,
      orderNumber: _purchaseOrderNumberController.text,
      status: _poStatusController.value,
    );
    ref.read(orderDraftNotifier).updateDraft(purchaseTracer, []);
    Future.microtask(() async {
      await getCurrentCompany();
    });
  }

  Future<void> getCurrentCompany() async {
    final currentUser = await ref
        .read(SharedResources.profileRepositoryProvider)
        .getCurrentProfile();
    final company = await ref
        .read(SharedResources.companyRepositoyProvider)
        .getMyCompany(currentUser!.companyId!);
    setState(() {
      _company = company;
    });
  }

  @override
  Widget build(BuildContext context) {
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
                final previewPdf = pw.Document();
                final printOutPdf = pw.Document();
                previewPdf.addPage(
                  pw.Page(
                    pageFormat: PdfPageFormat.a4,
                    margin: const pw.EdgeInsets.all(32),
                    build: (context) => buildOrderBody(
                      context,
                      _company!,
                      locations,
                      suppliers,
                      'UNIVERSAL COPY',
                      products,
                      orderDraft.draft,
                    ),
                  ),
                );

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
                                  current: true,
                                  onPress: null,
                                  child: Text(
                                    'Generate Order',
                                    style: context.theme.typography.sm.copyWith(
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
                                      color: context.theme.colors.border,
                                      borderRadius: BorderRadius.all(
                                        Radius.circular(7),
                                      ),
                                    ),
                                    child: Center(
                                      child: SizedBox(
                                        width:
                                            MediaQuery.of(context).size.width *
                                            0.35,
                                        height:
                                            MediaQuery.of(context).size.height *
                                            0.9,
                                        child: PdfPreview(
                                          padding: EdgeInsets.all(0),
                                          build: (format) async {
                                            final pdf = pw.Document();
                                            await Future.delayed(
                                              Duration(seconds: 2),
                                              () {
                                                pdf.addPage(
                                                  pw.Page(
                                                    pageFormat:
                                                        PdfPageFormat.a4,
                                                    margin:
                                                        const pw.EdgeInsets.all(
                                                          32,
                                                        ),
                                                    build:
                                                        (pw.Context context) =>
                                                            buildOrderBody(
                                                              context,
                                                              _company!,
                                                              locations,
                                                              suppliers,
                                                              'UNIVERSAL COPY',
                                                              products,
                                                              orderDraft.draft,
                                                            ),
                                                  ),
                                                );
                                              },
                                            );
                                            return pdf.save();
                                          },
                                          allowPrinting: false,
                                          allowSharing: false,
                                          canChangePageFormat: false,
                                          canChangeOrientation: false,
                                          canDebug: false,
                                          initialPageFormat: PdfPageFormat.a4,
                                          pdfFileName:
                                              "purchase_order_${DateTime.now().millisecondsSinceEpoch}.pdf",
                                          loadingWidget: const Center(
                                            child: SizedBox(
                                              width: 200,
                                              child: FProgress(),
                                            ),
                                          ),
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
                                            child: FTextFormField(
                                              control: FTextFieldControl.managed(
                                                controller:
                                                    _purchaseOrderNumberController,
                                                onChange: (value) {
                                                  if (value.text.isNotEmpty) {
                                                    setState(() {
                                                      purchaseTracer =
                                                          purchaseTracer
                                                              .copyWith(
                                                                orderNumber:
                                                                    value.text,
                                                              );
                                                      ref
                                                          .read(
                                                            orderDraftNotifier
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            purchaseTracer,
                                                            [],
                                                          );
                                                    });
                                                  }
                                                },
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
                                                onChange: (value) {
                                                  if (value != null) {
                                                    setState(() {
                                                      purchaseTracer =
                                                          purchaseTracer
                                                              .copyWith(
                                                                status: value,
                                                              );
                                                      ref
                                                          .read(
                                                            orderDraftNotifier
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            purchaseTracer,
                                                            [],
                                                          );
                                                    });
                                                  }
                                                },
                                              ),
                                              label: Text('Order Status'),
                                              description: Text(
                                                'Pending by default for draft orders.',
                                              ),
                                              validator: (value) {
                                                if (_poStatusController.value ==
                                                    null) {
                                                  return 'Please select order status';
                                                }
                                                return null;
                                              },
                                              enabled: false,
                                              format: (s) => s.value,
                                              children: [
                                                for (final type in [
                                                  POStatus.pending,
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
                                            child: FSelect<Supplier>.search(
                                              popoverControl:
                                                  FPopoverControl.managed(),
                                              control: FSelectControl.managed(
                                                controller: _supplierController,
                                                onChange: (value) {
                                                  if (value != null) {
                                                    setState(() {
                                                      purchaseTracer =
                                                          purchaseTracer
                                                              .copyWith(
                                                                supplierId:
                                                                    value.id,
                                                              );
                                                      ref
                                                          .read(
                                                            orderDraftNotifier
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            purchaseTracer,
                                                            [],
                                                          );
                                                    });
                                                  }
                                                },
                                              ),
                                              label: Text('Supplier'),
                                              hint: 'Select a supplier',
                                              filter: (query) => query.isEmpty
                                                  ? suppliers
                                                  : suppliers.where(
                                                      (s) => s.name
                                                          .toLowerCase()
                                                          .contains(
                                                            query.toLowerCase(),
                                                          ),
                                                    ),

                                              items: {
                                                for (final supplier
                                                    in suppliers)
                                                  supplier.name: supplier,
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FSelect<Location>.search(
                                              popoverControl:
                                                  FPopoverControl.managed(),
                                              control: FSelectControl.managed(
                                                controller:
                                                    _targetLocationController,
                                                onChange: (value) {
                                                  if (value != null) {
                                                    setState(() {
                                                      purchaseTracer =
                                                          purchaseTracer
                                                              .copyWith(
                                                                targetLocationId:
                                                                    value.id,
                                                              );
                                                      ref
                                                          .read(
                                                            orderDraftNotifier
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            purchaseTracer,
                                                            [],
                                                          );
                                                    });
                                                  }
                                                },
                                              ),
                                              label: Text('Recieving Branch'),
                                              hint: 'Select a branch',
                                              filter: (query) => query.isEmpty
                                                  ? locations
                                                  : locations.where(
                                                      (s) => s.name
                                                          .toLowerCase()
                                                          .startsWith(
                                                            query.toLowerCase(),
                                                          ),
                                                    ),

                                              items: {
                                                for (final location
                                                    in locations)
                                                  location.name: location,
                                              },
                                            ),
                                          ),

                                          SizedBox(
                                            width: 400,
                                            child: FDateField.calendar(
                                              control: FDateFieldControl.managed(
                                                controller:
                                                    _poDateController,
                                                onChange: (value) {
                                                  setState(() {
                                                    if (value != null) {
                                                      purchaseTracer =
                                                          purchaseTracer
                                                              .copyWith(
                                                                orderedAt:
                                                                    value,
                                                              );
                                                      ref
                                                          .read(
                                                            orderDraftNotifier
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            purchaseTracer,
                                                            [],
                                                          );
                                                    }
                                                  });
                                                },
                                              ),
                                              label: const Text('Ordered At'),
                                              description: const Text(
                                                'The date when the order was placed.',
                                              ),
                                              autovalidateMode:
                                                  AutovalidateMode
                                                      .onUnfocus,
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField.multiline(
                                              control: FTextFieldControl.managed(
                                                controller:
                                                    _orderNoteController,
                                                onChange: (value) {
                                                  if (value.text.isNotEmpty) {
                                                    setState(() {
                                                      purchaseTracer =
                                                          purchaseTracer
                                                              .copyWith(
                                                                notes:
                                                                    value.text,
                                                              );
                                                      ref
                                                          .read(
                                                            orderDraftNotifier
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            purchaseTracer,
                                                            [],
                                                          );
                                                    });
                                                  }
                                                },
                                              ),
                                              hint: 'Any additional notes...',
                                              label: Text('Additional Notes'),
                                              description: Text(
                                                'Will be displayed below the invoice and may include any conditions that are mandatory',
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FDivider(),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FButton(
                                              variant: .outline,
                                              onPress: () => showFSheet(
                                                side: FLayout.rtl,
                                                context: context,
                                                builder: (context) {
                                                  return AddOrderedItemsSheet(
                                                    side: FLayout.rtl,
                                                    products: products,
                                                    purchase: orderDraft
                                                        .draft
                                                        .purchase,
                                                    draftNotifier: orderDraft,
                                                  );
                                                },
                                              ),
                                              child: Text(
                                                'Add Order Item',
                                                style: context
                                                    .theme
                                                    .typography
                                                    .sm
                                                    .copyWith(
                                                      color: context
                                                          .theme
                                                          .colors
                                                          .primary,
                                                    ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FButton(
                                              variant: .outline,
                                              onPress: () async {
                                                if (orderDraft
                                                            .draft
                                                            .orderedItems ==
                                                        [] ||
                                                    orderDraft
                                                        .draft
                                                        .orderedItems
                                                        .isEmpty) {
                                                  if (context.mounted) {
                                                    showFToast(
                                                      context: context,
                                                      title: Text(
                                                        'Invalid Action',
                                                      ),
                                                      description: Text(
                                                        'There is no sold item to remove',
                                                      ),
                                                    );
                                                  }
                                                  return;
                                                }
                                                return await showFDialog(
                                                  useRootNavigator: true,
                                                  context: context,
                                                  builder: (context, style, animation) => FDialog(
                                                    constraints: BoxConstraints(
                                                      maxWidth: 400,
                                                    ),
                                                    animation: animation,
                                                    direction: Axis.horizontal,
                                                    actions: [
                                                      FButton(
                                                        variant: .outline,
                                                        child: Text('Cancel'),
                                                        onPress: () {
                                                          Navigator.of(
                                                            context,
                                                          ).pop();
                                                        },
                                                      ),
                                                      FButton(
                                                        variant: .outline,
                                                        child: Text(
                                                          'Remove Item',
                                                          style: context
                                                              .theme
                                                              .typography
                                                              .sm
                                                              .copyWith(
                                                                color: context
                                                                    .theme
                                                                    .colors
                                                                    .destructive,
                                                              ),
                                                        ),
                                                        onPress: () {
                                                          orderDraft
                                                              .draft
                                                              .orderedItems
                                                              .removeWhere(
                                                                (item) =>
                                                                    item.id ==
                                                                    _orderedItemsController
                                                                        .value!
                                                                        .id,
                                                              );
                                                          orderDraft
                                                              .notifyListeningWidgets();
                                                          Navigator.of(
                                                            context,
                                                          ).pop();
                                                        },
                                                      ),
                                                    ],
                                                    title: Column(
                                                      children: [
                                                        Text(
                                                          'Remove Order Item',
                                                          style: context
                                                              .theme
                                                              .typography
                                                              .sm
                                                              .copyWith(
                                                                color: context
                                                                    .theme
                                                                    .colors
                                                                    .destructive,
                                                              ),
                                                        ),
                                                        SizedBox(height: 7),
                                                      ],
                                                    ),
                                                    body: SizedBox(
                                                      width: 400,
                                                      child: FSelect<PurchaseOrderItem>.search(
                                                        clearable: true,
                                                        hint: 'Select item',
                                                        control:
                                                            FSelectControl.managed(
                                                              controller:
                                                                  _orderedItemsController,
                                                            ),
                                                        items: {
                                                          for (var item
                                                              in orderDraft
                                                                  .draft
                                                                  .orderedItems)
                                                            products
                                                                    .firstWhere(
                                                                      (
                                                                        product,
                                                                      ) =>
                                                                          product
                                                                              .id ==
                                                                          item.productId,
                                                                      orElse: () =>
                                                                          Product.empty(),
                                                                    )
                                                                    .skuBase:
                                                                item,
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                'Remove Ordered Item',
                                                style: context
                                                    .theme
                                                    .typography
                                                    .sm
                                                    .copyWith(
                                                      color: context
                                                          .theme
                                                          .colors
                                                          .destructive,
                                                    ),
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
                                            onPress: _isGenerating
                                                ? null
                                                : () async {
                                                    if (orderDraft
                                                                .draft
                                                                .purchase
                                                                .items ==
                                                            [] ||
                                                        orderDraft
                                                            .draft
                                                            .purchase
                                                            .items
                                                            .isEmpty) {
                                                      if (context.mounted) {
                                                        showFToast(
                                                          context: context,
                                                          title: Text(
                                                            'Incomplete Order',
                                                          ),
                                                          description: Text(
                                                            'Some vital information is missing',
                                                          ),
                                                        );
                                                      }
                                                      return;
                                                    }
                                                    if (_formKey.currentState!
                                                            .validate() &&
                                                        orderDraft
                                                                .draft
                                                                .purchase
                                                                .status ==
                                                            POStatus.pending) {
                                                      setState(
                                                        () => _isGenerating =
                                                            true,
                                                      );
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
                                                        final purchaseDraft = PurchaseOrder(
                                                          companyId:
                                                              currentUser!
                                                                  .companyId!,
                                                          id: _purchaseId,
                                                          items: orderDraft
                                                              .draft
                                                              .orderedItems,
                                                          orderNumber:
                                                              orderDraft
                                                                  .draft
                                                                  .purchase
                                                                  .orderNumber,
                                                          orderedAt: orderDraft
                                                              .draft
                                                              .purchase
                                                              .orderedAt,
                                                          supplierId: orderDraft
                                                              .draft
                                                              .purchase
                                                              .supplierId,
                                                          notes: orderDraft
                                                              .draft
                                                              .purchase
                                                              .notes,
                                                          status: orderDraft
                                                              .draft
                                                              .purchase
                                                              .status,
                                                          targetLocationId:
                                                              orderDraft
                                                                  .draft
                                                                  .purchase
                                                                  .targetLocationId,
                                                        );
                                                        await ref
                                                            .read(
                                                              SharedResources
                                                                  .purchaseRepositoryProvider,
                                                            )
                                                            .createPurchaseOrder(
                                                              purchaseDraft,
                                                            );
                                                        CacheInvalidationService.setUserActive(
                                                          true,
                                                        );
                                                        ref.invalidate(
                                                          SharedResources
                                                              .purchasesNotifierProvider,
                                                        );
                                                        printOutPdf.addPage(
                                                          pw.Page(
                                                            pageFormat:
                                                                PdfPageFormat
                                                                    .a4
                                                                    .portrait,
                                                            margin:
                                                                const pw.EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      20,
                                                                  vertical: 32,
                                                                ),
                                                            build: (context) {
                                                              return pw.Row(
                                                                children: [
                                                                  pw.Expanded(
                                                                    child: buildOrderBody(
                                                                      context,
                                                                      _company!,
                                                                      locations,
                                                                      suppliers,
                                                                      'UNIVERSAL COPY',
                                                                      products,
                                                                      orderDraft
                                                                          .draft,
                                                                    ),
                                                                  ),
                                                                ],
                                                              );
                                                            },
                                                          ),
                                                        );
                                                        await Printing.layoutPdf(
                                                          onLayout: (format) =>
                                                              printOutPdf
                                                                  .save(),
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
                                                              'Insert Error',
                                                            ),
                                                            description: Text(
                                                              'Error message: $e',
                                                            ),
                                                          );
                                                        }
                                                      } finally {
                                                        CacheInvalidationService.setUserActive(
                                                          false,
                                                        );
                                                        ref
                                                                .read(
                                                                  SharedResources
                                                                      .threadActivityProvider
                                                                      .notifier,
                                                                )
                                                                .state =
                                                            false;
                                                        if (mounted)
                                                          setState(
                                                            () =>
                                                                _isGenerating =
                                                                    false,
                                                          );
                                                      }
                                                    }
                                                  },
                                            child: _isGenerating
                                                ? const SizedBox(
                                                    width: 16,
                                                    height: 16,
                                                    child:
                                                        CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                        ),
                                                  )
                                                : Text('Generate'),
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
