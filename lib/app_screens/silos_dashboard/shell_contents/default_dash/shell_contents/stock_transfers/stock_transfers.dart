import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/transfers/transfer_models/stock_transfer_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/stock_transfers/transfers_printout.dart';

class StockTransfers extends ConsumerStatefulWidget {
  const StockTransfers({super.key});

  @override
  ConsumerState<StockTransfers> createState() => _StockTransfersState();
}

class _StockTransfersState extends ConsumerState<StockTransfers>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    _popoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _popoverController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locations = ref.read(SharedResources.locationsNotifierProvider);
    final profiles = ref.read(SharedResources.profilesNotifierProvider);
    final stockTransfersAsync = ref.watch(
      SharedResources.stockTransferNotifierProvider,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      color: context.theme.colors.background,
      alignment: Alignment.center,
      child: Column(
        spacing: 30,
        children: [
          Row(
            spacing: 10,
            children: [
              const SizedBox(width: 10),
              FBreadcrumb(
                children: [
                  FBreadcrumbItem(onPress: null, child: const Text('The Silo')),
                  FBreadcrumbItem(
                    onPress: null,
                    child: Text(SharedResources.managerLocation!.name),
                  ),
                  FBreadcrumbItem(
                    current: true,
                    onPress: null,
                    child: Text('Stock Transfers', style: context.theme.typography.sm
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
              SizedBox(
                width: 400,
                child: FTextField(
                  hint: 'Search dispatch note number...',
                  control: FTextFieldControl.managed(
                    onChange: (value) {
                      setState(() {
                        searchQuery = value.text;
                      });
                    },
                  ),
                ),
              ),
              FButton.icon(
                onPress: () {
                  ref
                          .read(SharedResources.threadActivityProvider.notifier)
                          .state =
                      true;
                  setState(() {
                    ref.invalidate(SharedResources.transferNotifierProvider);
                  });
                  ref
                          .read(SharedResources.threadActivityProvider.notifier)
                          .state =
                      false;
                },
                child: Icon(
                  FIcons.refreshCw,
                  color: context.theme.colors.primary,
                ),
              ),
              FButton.icon(
                onPress: () async {
                  final transfers = stockTransfersAsync.valueOrNull;
                  final locationsList = locations.valueOrNull;
                  final profilesList = profiles.valueOrNull;
                  final products = ref.read(SharedResources.productsNotifierProvider).valueOrNull;

                  if (transfers == null || locationsList == null || 
                      profilesList == null || products == null || transfers.isEmpty) {
                    showFToast(
                      context: context,
                      title: const Text('No transfers to print'),
                      description: const Text(
                        'Please wait for the transfers data to finish loading.',
                      ),
                    );
                    return;
                  }

                  try {
                    ref
                            .read(SharedResources.threadActivityProvider.notifier)
                            .state =
                        true;

                    // Apply the same search filter as the table
                    final filteredTransfers = transfers.where((item) {
                      final matchesSearch =
                          item.transferNumber.toLowerCase().contains(
                            searchQuery.toLowerCase(),
                          );
                      return matchesSearch;
                    }).toList();

                    await Printing.layoutPdf(
                      onLayout: (PdfPageFormat format) async {
                        final pdf = pw.Document();

                        pdf.addPage(
                          pw.MultiPage(
                            pageFormat: format.copyWith(
                              marginBottom: 20,
                              marginTop: 20,
                              marginLeft: 20,
                              marginRight: 20,
                            ),
                            build: (pw.Context context) {
                              return buildTransfersPrintoutBody(
                                context,
                                filteredTransfers,
                                products,
                                locationsList,
                                profilesList,
                              );
                            },
                          ),
                        );

                        return pdf.save();
                      },
                    );
                  } catch (e) {
                    if (context.mounted) {
                      showFToast(
                        context: context,
                        title: const Text('Error during print operation'),
                        description: Text('Error: $e'),
                      );
                    }
                  } finally {
                    ref
                            .read(SharedResources.threadActivityProvider.notifier)
                            .state =
                        false;
                  }
                },
                child: Icon(
                  FIcons.printer,
                  color: context.theme.colors.primary,
                ),
              ),
              FButton.icon(
                onPress: () {
                  context.go('/clerk/pending-transfers/generate-note');
                },
                child: Icon(FIcons.plus, color: context.theme.colors.primary),
              ),
            ],
          ),
          Expanded(
            child: stockTransfersAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) =>
                  Center(child: Text('Stock Transfers Error: $error')),
              data: (transfers) {
                return locations.when(
                  loading: () => LockedThread(),
                  error: (error, stack) =>
                      Center(child: Text('Locations Error: $error')),
                  data: (locations) {
                    return profiles.when(
                      loading: () => LockedThread(),
                      error: (error, stack) =>
                          Center(child: Text('Profiles Error: $error')),
                      data: (profiles) {
                        final entries = transfers.where((item) {
                        final matchesSearch =
                            item.transferNumber.toLowerCase().contains(
                              searchQuery.toLowerCase(),
                            );

                        return matchesSearch;
                      }).toList();
                        if (transfers.isEmpty) {
                          debugPrint('$transfers');
                          return Center(
                            child: Column(
                              spacing: 10,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'No transfer has been made.',
                                  style: context.theme.typography.sm.copyWith(
                                    color: context.theme.colors.primary,
                                  ),
                                ),
                                SizedBox(
                                  width: 135,
                                  child: FButton(
                                    variant: .outline,
                                    onPress: () {
                                      context.go('/clerk/pending-transfers/generate-note');
                                    },
                                    child: Text(
                                      'Create transfer',
                                      style: context.theme.typography.sm
                                          .copyWith(
                                            color: context.theme
                                                .extension<Accent>()
                                                .color,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }
                        return InteractiveDataTable<StockTransfer>(
                          items: entries,
                          actionsBuilder: (transfer) => FPopoverMenu(
                            control: FPopoverControl.managed(),
                            menu: [
                              FItemGroup(
                                children: [
                                  FItem(
                                    title: Text('View Transferred Items'),
                                    onPress: () {
                                      _popoverController!.hide();
                                      context.push(
                                        extra: transfer.items,
                                        '/clerk/stock-transfers/transferred-items/${transfer.transferNumber}',
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                            builder: (context, controller, child) =>
                                FButton.icon(
                                  variant: .ghost,
                                  onPress: controller.toggle,
                                  child: const Icon(FIcons.ellipsis),
                                ),
                          ),
                          columns: [
                            InteractiveTableColumn(
                              title: 'Transfer Number',
                              builder: (p) => Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  p.transferNumber,
                                  style: context.theme.typography.sm.copyWith(
                                    color: context.theme.colors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              flex: 2,
                            ),
                            InteractiveTableColumn(
                              title: 'From Branch',
                              builder: (p) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    locations
                                        .firstWhere(
                                          (element) =>
                                              element.id == p.fromBranchId,
                                        )
                                        .name,
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                              flex: 2,
                            ),
                            InteractiveTableColumn(
                              title: 'To Branch',
                              builder: (p) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    locations
                                        .firstWhere(
                                          (element) =>
                                              element.id == p.toBranchId,
                                        )
                                        .name,
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                              flex: 2,
                            ),
                            InteractiveTableColumn(
                              title: 'Created by',
                              builder: (p) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    profiles
                                            .firstWhere(
                                              (element) =>
                                                  element.id == p.senderId,
                                            )
                                            .fullName ??
                                        'Unknown',
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                              flex: 2,
                            ),
                            InteractiveTableColumn(
                              title: 'Approved By',
                              builder: (p) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    profiles
                                            .firstWhere(
                                              (element) =>
                                                  element.id == p.receiverId,
                                            )
                                            .fullName ??
                                        'Unknown',
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                              flex: 2,
                            ),
                            InteractiveTableColumn(
                              title: 'Completed at',
                              builder: (p) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    DateFormat(
                                      'dd/MM/yyyy HH:mm',
                                    ).format(p.completedAt),
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                );
                              },
                              flex: 2,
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
    );
  }
}
