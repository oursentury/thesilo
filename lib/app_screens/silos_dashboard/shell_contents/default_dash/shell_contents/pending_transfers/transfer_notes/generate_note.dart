import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:printing/printing.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/printout/draft_notifier.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/printout/note_print.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/transfer_notes/persistent_forms/add_items.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/transfers/transfer_models/pending_transfer_model.dart';
import 'package:thesilo/data_services/transfers/transferred_item.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

class GenerateTransferNote extends ConsumerStatefulWidget {
  const GenerateTransferNote({super.key});

  @override
  ConsumerState<GenerateTransferNote> createState() =>
      _GenerateTransferNoteState();
}

class _GenerateTransferNoteState extends ConsumerState<GenerateTransferNote> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _dispatchDriverNameController =
      TextEditingController();
  final TextEditingController _dispatchVehicleNumberController =
      TextEditingController();
  final TextEditingController _disptacherPhoneController =
      TextEditingController();
  final FSelectController<Location> _toBranchController =
      FSelectController<Location>();
  final TextEditingController _additionalNotesController =
      TextEditingController();
  final Map<String, String> _transferMetadata = {
    'dispatcher': '',
    'vehicle_number': '',
    'dispatcher_phone': '',
    'additional_notes': '',
  };
  final String _transferId = Uuid().v4();
  PendingTransfer transferTracer = PendingTransfer.empty();

  @override
  void initState() {
    _dispatchDriverNameController.addListener(() {
      if (_dispatchDriverNameController.value.text.isNotEmpty) {
        _transferMetadata['dispatcher'] =
            _dispatchDriverNameController.value.text;
        setState(() {
          transferTracer = transferTracer.copyWith(metadata: _transferMetadata);
          ref
              .read(transferNoteDraftProvider.notifier)
              .updateDraft(transferTracer, []);
        });
      }
    });
    _disptacherPhoneController.addListener(() {
      if (_disptacherPhoneController.text.isNotEmpty) {
        _transferMetadata['dispatcher_phone'] = _disptacherPhoneController.text;
        setState(() {
          transferTracer = transferTracer.copyWith(metadata: _transferMetadata);
          ref
              .read(transferNoteDraftProvider.notifier)
              .updateDraft(transferTracer, []);
        });
      }
    });
    _dispatchVehicleNumberController.addListener(() {
      if (_dispatchVehicleNumberController.text.isNotEmpty) {
        _transferMetadata['vehicle_number'] =
            _dispatchVehicleNumberController.text;
        setState(() {
          transferTracer = transferTracer.copyWith(metadata: _transferMetadata);
          ref
              .read(transferNoteDraftProvider.notifier)
              .updateDraft(transferTracer, []);
        });
      }
    });

    _additionalNotesController.addListener(() {
      if (_additionalNotesController.text.isNotEmpty) {
        _transferMetadata['additional_notes'] = _additionalNotesController.text;
        setState(() {
          transferTracer = transferTracer.copyWith(metadata: _transferMetadata);
          ref
              .read(transferNoteDraftProvider.notifier)
              .updateDraft(transferTracer, []);
        });
      }
    });

    _toBranchController.addListener(() {
      if (_toBranchController.value != null) {
        setState(() {
          transferTracer = transferTracer.copyWith(

            toBranchId: _toBranchController.value!.id,
          );
          ref
              .read(transferNoteDraftProvider.notifier)
              .updateDraft(transferTracer, []);
        });
      }
    });
    generateTransferNumber();
    super.initState();
  }

  void generateTransferNumber() {
    final String transferNumber = Miscellaneous.generateTransferNumber();
    setState(() {
      transferTracer = transferTracer.copyWith(transferNumber: transferNumber);
      ref
          .read(transferNoteDraftProvider.notifier)
          .updateDraft(transferTracer, []);
    });
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    final inventoryAsync = ref.watch(SharedResources.inventoryNotifierProvider);
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final transferDraft = ref.watch(transferNoteDraftProvider);

    return productsAsync.when(
      loading: () => const LockedThread(),
      error: (error, stackTrace) => Center(child: Text(error.toString())),
      data: (products) {
        return inventoryAsync.when(
          error: (error, stack) =>
              Center(child: Text('Inventory retrieval Error: $error')),
          loading: () => const LockedThread(),
          data: (inventory) {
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
                    build: (context) => buildTransferNoteBody(
                      context,
                      'RECIPIENT COPY',
                      products,
                      locations,
                      transferDraft.draft,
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
                                  child: Text(
                                    SharedResources.managerLocation!.name,
                                  ),
                                ),
                                FBreadcrumbItem(
                                  onPress: null,
                                  child: const Text('Pending Transfers'),
                                ),
                                FBreadcrumbItem(
                                  current: true,
                                  onPress: null,
                                  child: Text('Generate Transfer Note', style: context.theme.typography.sm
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
                                    SharedResources.salesNotifierProvider,
                                  );
                                  transferDraft.clearDraft();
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
                                            pdf.addPage(
                                              pw.Page(
                                                pageFormat: PdfPageFormat.a4,
                                                margin: const pw.EdgeInsets.all(
                                                  32,
                                                ),
                                                build: (pw.Context context) =>
                                                    buildTransferNoteBody(
                                                      context,
                                                      'RECIPIENT COPY',
                                                      products,
                                                      locations,
                                                      transferDraft.draft,
                                                    ),
                                              ),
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
                                              "dispatch_${DateTime.now().millisecondsSinceEpoch}.pdf",
                                          loadingWidget: const Center(
                                            child: SizedBox(
                                              width: 30,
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
                                              child: FSelect<Location>.search(
                                                items: {
                                                  for (final location
                                                      in locations)
                                                    location.name: location,
                                                },
                                                control: FSelectControl.managed(
                                                  controller: _toBranchController,
                                                  onChange: (value) {
                                                    if (value != null) {
                                                      setState(() {
                                                        transferTracer =

                                                          transferTracer

                                                              .copyWith(
                                                                          toBranchId:

                                                                    value.id,
                                                                        );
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
                                                label: Text('Recipient Branch'),
                                                autovalidateMode:

                                                  AutovalidateMode.onUnfocus,
                                                validator: (value) {
                                                  if (_toBranchController.value ==

                                                    null) {
                                                    return 'Please select a recipient branch';
                                                  }
                                                  if (_toBranchController

                                                        .value!

                                                        .id ==

                                                    SharedResources

                                                        .managerLocation!

                                                        .id) {
                                                    return 'Recipient branch cannot be the same as the sender branch';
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
                                                    _dispatchDriverNameController,
                                                onChange: (value) {
                                                  if (value.text.isNotEmpty) {
                                                    setState(() {
                                                      transferTracer =
                                                          transferTracer.copyWith(
                                                            metadata: {
                                                              ...transferTracer
                                                                  .metadata,
                                                              'dispatch_driver':
                                                                  value.text,
                                                            },
                                                          );
                                                      ref
                                                          .read(
                                                            transferNoteDraftProvider
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            transferTracer,
                                                            [],
                                                          );
                                                    });
                                                  }
                                                },
                                              ),
                                              label: Text('Dispatcher\'s Name'),
                                              hint: 'e.g John Doe',
                                              description: Text(
                                                'This is the name of the dispatcher',
                                              ),
                                              validator: (value) {
                                                if (value != null &&
                                                    value.isNotEmpty) {
                                                  return null;
                                                }
                                                return 'Please enter a valid name';
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField(
                                              control: FTextFieldControl.managed(
                                                controller:
                                                    _dispatchVehicleNumberController,
                                                onChange: (value) {
                                                  if (value.text.isNotEmpty) {
                                                    setState(() {
                                                      transferTracer =
                                                          transferTracer.copyWith(
                                                            metadata: {
                                                              ...transferTracer
                                                                  .metadata,
                                                              'vehicle_number':
                                                                  value.text,
                                                            },
                                                          );
                                                      ref
                                                          .read(
                                                            transferNoteDraftProvider
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            transferTracer,
                                                            [],
                                                          );
                                                    });
                                                  }
                                                },
                                              ),
                                              label: Text('Vehicle Number'),
                                              hint: 'e.g. ABC123',
                                              validator: (value) {
                                                if (value != null &&
                                                    value.isNotEmpty) {
                                                  return null;
                                                }
                                                return 'Invalid vehicle number';
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField(
                                              control: FTextFieldControl.managed(
                                                controller:
                                                    _disptacherPhoneController,
                                                onChange: (value) {
                                                  if (value.text.isNotEmpty) {
                                                    setState(() {
                                                      transferTracer =
                                                          transferTracer.copyWith(
                                                            metadata: {
                                                              ...transferTracer
                                                                  .metadata,
                                                              'dispatcher_phone':
                                                                  value.text,
                                                            },
                                                          );
                                                      ref
                                                          .read(
                                                            transferNoteDraftProvider
                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            transferTracer,
                                                            [],
                                                          );
                                                    });
                                                  }
                                                },
                                              ),
                                              label: Text(
                                                'Dispatcher\'s Phone',
                                              ),
                                              hint: 'e.g. +234-919 999 5677',
                                              validator: (value) {
                                                if (value == null ||
                                                    value.isEmpty) {
                                                  return 'Dispatcher\'s phone is required';
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 400,
                                            child: FTextFormField.multiline(
                                              control: FTextFieldControl.managed(
                                                controller:
                                                    _additionalNotesController,
                                                onChange: (value) {
                                                    setState(() {
                                                      transferTracer =

                                                          transferTracer.copyWith(
                                                            metadata: {
                                                              ...transferTracer
                                                                  .metadata,
                                                              'additional_notes':
                                                                  value.text,
                                                            },
                                                          );
                                                      ref
                                                          .read(
                                                            transferNoteDraftProvider

                                                                .notifier,
                                                          )
                                                          .updateDraft(
                                                            transferTracer,
                                                            [],
                                                          );
                                                    });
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
                                                  return AddItemsSheet(
                                                    inventoryItems: inventory,
                                                    side: FLayout.rtl,
                                                    products: products,
                                                    transfer: transferDraft
                                                        .draft
                                                        .pendingTransfer,
                                                    draftNotifier:
                                                        transferDraft,
                                                  );
                                                },
                                              ),
                                              child: Text(
                                                'Add Transferred Item',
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
                                              variant: FButtonVariant.outline,
                                              onPress: () async {
                                                if (transferDraft.draft.transferredItems.isEmpty) {
                                                  if (context.mounted) {
                                                    showFToast(
                                                      context: context,
                                                      title: const Text('Invalid Action'),
                                                      description: const Text('There is no transferred item to remove'),
                                                    );
                                                  }
                                                  return;
                                                }

                                                // Create FRESH controller for this dialog only
                                                final removeController = FSelectController<TransferredItem>();

                                                await showFDialog(
                                                  useRootNavigator: true,
                                                  context: context,
                                                  builder: (context, style, animation) => FDialog(
                                                    constraints: const BoxConstraints(maxWidth: 400),
                                                    animation: animation,
                                                    direction: Axis.horizontal,
                                                    actions: [
                                                      FButton(
                                                        variant: FButtonVariant.outline,
                                                        child: const Text('Cancel'),
                                                        onPress: () => Navigator.of(context).pop(),
                                                      ),
                                                      FButton(
                                                        variant: FButtonVariant.outline,
                                                        child: Text(
                                                          'Remove Item',
                                                          style: context.theme.typography.sm.copyWith(
                                                            color: context.theme.colors.destructive,
                                                          ),
                                                        ),
                                                        onPress: () {
                                                          final selected = removeController.value;
                                                          if (selected == null) {
                                                            if (context.mounted) {
                                                              showFToast(
                                                                context: context,
                                                                title: const Text('No Selection'),
                                                                description: const Text('Please select an item to remove'),
                                                              );
                                                            }
                                                            return;
                                                          }
                                                          // Remove using your InvoiceDraftNotifier pattern
                                                          final updatedTransferredItems = [...transferDraft.draft.transferredItems];
                                                          updatedTransferredItems.removeWhere((item) => item.id == selected.id);
                                                          ref.read(transferNoteDraftProvider.notifier).updateDraft(
                                                            transferDraft.draft.pendingTransfer,
                                                            updatedTransferredItems
                                                          );
                                                          Navigator.of(context).pop();
                                                        },
                                                      ),
                                                    ],
                                                    title: Column(
                                                      children: [
                                                        Text(
                                                          'Remove Transferred Item',
                                                          style: context.theme.typography.sm.copyWith(
                                                            color: context.theme.colors.destructive,
                                                          ),
                                                        ),
                                                        const SizedBox(height: 7),
                                                      ],
                                                    ),
                                                    body: SizedBox(
                                                      width: 400,
                                                      child: FSelect<TransferredItem>.search(
                                                        clearable: true,
                                                        hint: 'Select item',
                                                        control: FSelectControl.managed(controller: removeController),
                                                        items: {
                                                          for (var item in transferDraft.draft.transferredItems)
                                                            products.firstWhere(
                                                              (product) => product.id == item.productId,
                                                              orElse: () => Product.empty(),
                                                            ).skuBase: item,
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                'Remove Sold Item',
                                                style: context.theme.typography.sm.copyWith(
                                                  color: context.theme.colors.destructive,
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
                                                transferDraft.clearDraft();
                                              });
                                              context.pop();
                                            },
                                            child: Text('Cancel'),
                                          ),
                                          FButton(
                                            onPress: () async {
                                              if (!_formKey.currentState!

                                                      .validate() ||

                                                  transferDraft
                                                          .draft
                                                          .transferredItems

                                                      .isEmpty ||

                                                  transferDraft
                                                              .draft
                                                              .transferredItems ==

                                                      []) {
                                                if (context.mounted) {
                                                  showFToast(
                                                    context: context,
                                                    title: Text(
                                                      'Incomplete Invoice',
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

                                                  transferDraft
                                                          .draft
                                                          .transferredItems

                                                      .isNotEmpty &&

                                                  transferDraft
                                                              .draft
                                                              .transferredItems !=

                                                      []) {
                                                ref
                                                        .read(
                                                          SharedResources
                                                              .threadActivityProvider
                                                              .notifier,
                                                        )
                                                        .state =
                                                    true;
                                                try {
                                                  final newTransferNote =

                                                      PendingTransfer(
                                                            id: _transferId,
                                                            companyId:

                                                            SharedResources
                                                                        .managerCompany!
                                                                        .id,
                                                            metadata: transferDraft

                                                            .draft

                                                            .pendingTransfer

                                                            .metadata,
                                                            transferNumber:

                                                            transferDraft
                                                                        .draft
                                                                        .pendingTransfer
                                                                        .transferNumber,
                                                            items: transferDraft
                                                                .draft
                                                                .transferredItems,
                                                            senderId:

                                                            SharedResources
                                                                        .managerProfile!
                                                                        .id,
                                                            fromBranchId:

                                                            SharedResources

                                                                .managerLocation!

                                                                .id,
                                                            toBranchId:

                                                            _toBranchController

                                                                .value!

                                                                .id,
                                                            createdAt:

                                                            DateTime.now(),
                                                          );
                                                  if (newTransferNote.items ==

                                                          [] ||

                                                      newTransferNote

                                                          .items

                                                          .isEmpty) {
                                                    return;
                                                  }
                                                  await ref
                                                      .read(
                                                        SharedResources
                                                            .transferRepositoryProvider,
                                                      )
                                                      .createTransfer(
                                                        newTransferNote,
                                                      );
                                                  printOutPdf.addPage(
                                                    pw.Page(
                                                      pageFormat: PdfPageFormat
                                                          .a4
                                                          .landscape,
                                                      margin:
                                                          const pw.EdgeInsets.symmetric(
                                                            horizontal: 20,
                                                            vertical: 32,
                                                          ),
                                                      build: (context) {
                                                        return pw.Row(
                                                          children: [
                                                            pw.Expanded(
                                                              child: buildTransferNoteBody(
                                                                context,
                                                                'RECIPIENT COPY',
                                                                products,
                                                                locations,
                                                                transferDraft
                                                                    .draft,
                                                              ),
                                                            ),
                                                            pw.Container(
                                                              margin:
                                                                  const pw.EdgeInsets.symmetric(
                                                                    horizontal:
                                                                        10,
                                                                  ),
                                                              height: double
                                                                  .infinity,
                                                              child: pw.VerticalDivider(
                                                                color:
                                                                    PdfColor.fromInt(
                                                                      0xFF2D2A6E,
                                                                    ),
                                                                thickness: 1,
                                                                borderStyle: pw
                                                                    .BorderStyle
                                                                    .dashed,
                                                              ),
                                                            ),
                                                            pw.Expanded(
                                                              child:

                                                                  buildTransferNoteBody(
                                                                        context,
                                                                        'LOCAL COPY',
                                                                        products,
                                                                        locations,
                                                                        transferDraft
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
                                                        printOutPdf.save(),
                                                  );
                                                  setState(() {
                                                    ref.invalidate(
                                                      SharedResources
                                                          .transferNotifierProvider,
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
                                                        'Insert Error',
                                                      ),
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
                                            child: Text('Generate'),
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
