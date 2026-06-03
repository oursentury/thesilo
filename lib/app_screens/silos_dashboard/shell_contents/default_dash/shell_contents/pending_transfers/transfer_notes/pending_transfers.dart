import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:printing/printing.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/printout/draft_notifier.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/pending_transfers/printout/note_print.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/transfers/transfer_models/pending_transfer_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

class PendingTransfers extends ConsumerStatefulWidget {
  const PendingTransfers({super.key});

  @override
  ConsumerState<PendingTransfers> createState() => _PendingTransfersState();
}

class _PendingTransfersState extends ConsumerState<PendingTransfers>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;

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
    final pendingTransfersAsync = ref.watch(
      SharedResources.transferNotifierProvider,
    );
    final printOutPdf = pw.Document();
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);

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
                    child: Text('Pending Transfers', style: context.theme.typography.sm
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
                onPress: () {
                  context.go('/clerk/pending-transfers/generate-note');
                },
                child: Icon(FIcons.plus, color: context.theme.colors.primary),
              ),
            ],
          ),
          Expanded(
            child: pendingTransfersAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) =>
                  Center(child: Text('Pending Transfers Error: $error')),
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
                        if (transfers.isEmpty) {
                          debugPrint('$transfers');
                          return Center(
                            child: Column(
                              spacing: 10,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'All transfers have been attended to',
                                  style: context.theme.typography.sm.copyWith(
                                    color: context.theme.colors.primary,
                                  ),
                                ),
                                SizedBox(
                                  width: 135,
                                  child: FButton(
                                    variant: .outline,
                                    onPress: () {},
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
                        return InteractiveDataTable<PendingTransfer>(
                          items: transfers,
                          actionsBuilder: (transfer) => FPopoverMenu(
                            control: FPopoverControl.managed(),
                            menu: [
                              FItemGroup(
                                children: [
                                  FItem(
                                    title: Text('View Transferred Items'),
                                    onPress: () {
                                      _popoverController!.toggle;
                                      context.push(
                                        extra: transfer.items,
                                        '/clerk/pending-transfers/transferred-items/${transfer.transferNumber}/${transfer.id}/${transfer.toBranchId}',
                                      );
                                    },
                                  ),
                                ],
                              ),
                              FItemGroup(
                                children: [
                                  FItem(
                                    title: Text('Reprint Invoice'),
                                    onPress: () async {
                                      ref
                                              .read(
                                                SharedResources
                                                    .threadActivityProvider
                                                    .notifier,
                                              )
                                              .state =
                                          true;
                                      try {
                                        final TransferNoteDraft draft = TransferNoteDraft(
                                          pendingTransfer: transfer,
                                          transferredItems: transfer.items,
                                        );
                                        _popoverController!.hide();
                                        productsAsync.when(
                                          loading: () => LockedThread(),
                                          error: (error, stack) => showFToast(
                                            context: context,
                                            title: Text(
                                              'Error while trying to reprint dispatch: $error',
                                            ),
                                          ),
                                          data: (products) async {
                                            printOutPdf.addPage(
                                              pw.Page(
                                                pageFormat: PdfPageFormat.a4.landscape,
                                                margin: const pw.EdgeInsets.symmetric(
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
                                                          draft,
                                                        ),
                                                      ),
                                                      pw.Container(
                                                        margin:
                                                            const pw.EdgeInsets.symmetric(
                                                              horizontal: 10,
                                                            ),
                                                        height: double.infinity,
                                                        child: pw.VerticalDivider(
                                                          color: PdfColor.fromInt(
                                                            0xFF2D2A6E,
                                                          ),
                                                          thickness: 1,
                                                          borderStyle:
                                                              pw.BorderStyle.dashed,
                                                        ),
                                                      ),
                                                      pw.Expanded(
                                                        child: buildTransferNoteBody(
                                                          context,
                                                          'LOCAL COPY',
                                                          products,
                                                          locations,
                                                          draft,
                                                        ),
                                                      ),
                                                    ],
                                                  );
                                                },
                                              ),
                                            );
                                            await Printing.layoutPdf(
                                              onLayout: (format) => printOutPdf.save(),
                                            );
                                          },
                                        );
                                      } catch (e) {
                                        showFToast(
                                          context: context,
                                          title: Text(
                                            'Error while trying to reprint dispatch: $e',
                                          ),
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
                              )),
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
                                ));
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
                                        (element) => element.id == p.toBranchId,
                                      )
                                      .name,
                                  style: context.theme.typography.sm.copyWith(
                                    color: context.theme.colors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ));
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
                                ));
                              },
                              flex: 2,
                            ),
                            InteractiveTableColumn(
                              title: 'Created at',
                              builder: (p) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                  DateFormat(
                                    'dd/MM/yyyy HH:mm',
                                  ).format(p.createdAt),
                                  style: context.theme.typography.sm.copyWith(
                                    color: context.theme.colors.primary,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ));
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
