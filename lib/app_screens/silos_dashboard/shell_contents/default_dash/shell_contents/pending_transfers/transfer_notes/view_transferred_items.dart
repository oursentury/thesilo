import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/transfers/transferred_item.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class ViewTransferredItems extends ConsumerStatefulWidget {
  final List<TransferredItem> transferredItems;
  final String? transferId;
  final String? location;
  final String transferNumber;
  final String ancestor;
  const ViewTransferredItems({
    super.key,
    required this.transferredItems,
    this.transferId,
    this.location,
    required this.transferNumber,
    required this.ancestor,
  });

  @override
  ConsumerState<ViewTransferredItems> createState() =>
      _ViewTransferredItemState();
}

class _ViewTransferredItemState extends ConsumerState<ViewTransferredItems> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    return productsAsync.when(
      loading: () => LockedThread(),
      error: (error, stackTrace) => Center(child: Text(error.toString())),
      data: (products) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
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
                        child: ref.read(SharedResources.adminRoleProvider.notifier).state == true ? Text(SharedResources.managerCompany!.name) : Text(SharedResources.managerLocation!.name),
                      ),
                      FBreadcrumbItem(
                        current: false,
                        onPress: null,
                        child: Text(widget.ancestor),
                      ),
                      FBreadcrumbItem(
                        current: false,
                        onPress: null,
                        child: Text(widget.transferNumber),
                      ),
                      FBreadcrumbItem(
                        current: true,
                        onPress: null,
                        child: Text('Transferred Items', style: context.theme.typography.sm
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
                      context.pop();
                    },
                    child: Icon(
                      FIcons.arrowLeft,
                      color: context.theme.colors.primary,
                    ),
                  ),
                  if (widget.location != null &&
                      SharedResources.managerLocation!.id ==
                          widget.location) ...[
                    SizedBox(width: 10),
                    FButton.icon(
                      variant: .outline,
                      onPress: () => showFDialog(
                        context: context,
                        builder: (context, style, animation) => FDialog(
                          animation: animation,
                          direction: Axis.horizontal,
                          title: Text(
                            'Are you absolutely sure?',
                            style: context.theme.typography.lg.copyWith(
                              color: context.theme.colors.destructive,
                            ),
                          ),
                          body: Text(
                            'This action cannot be undone. This will permanently delete the transfer and revert quantities involved to the original location.',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.destructive,
                            ),
                          ),
                          actions: [
                            FButton(
                              variant: .outline,
                              child: const Text('Cancel'),
                              onPress: () => Navigator.of(context).pop(),
                            ),
                            FButton(
                              variant: .destructive,
                              child: const Text('Continue'),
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
                                  await ref
                                      .read(
                                        SharedResources
                                            .transferNotifierProvider.notifier,
                                      )
                                      .rejectTransfer(
                                        widget.transferId!,
                                      );
                                  context.mounted
                                      ? context.go('/clerk/stock-tracking')
                                      : null;
                                } catch (e) {
                                  if (context.mounted) {
                                    showFToast(
                                      context: context,
                                      title: Text('Processing Error'),
                                      description: Text('Error message: $e'),
                                    );
                                  }
                                  debugPrint(
                                    'Error occurred while trying to process response: $e',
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
                      ),
                      child: Text(
                        'Reject',
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.destructive,
                        ),
                      ),
                    ),
                    SizedBox(width: 10),
                    FButton.icon(
                      variant: .outline,
                      onPress: () => showFDialog(
                        context: context,
                        builder: (context, style, animation) => FDialog(
                          animation: animation,
                          direction: Axis.horizontal,
                          title: Text(
                            'Are you absolutely sure?',
                            style: context.theme.typography.lg.copyWith(
                              color: context.theme.colors.destructive,
                            ),
                          ),
                          body: Text(
                            'This action cannot be undone. This will permanently transfer the quantities involved to your location.',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.destructive,
                            ),
                          ),
                          actions: [
                            FButton(
                              variant: .outline,
                              child: const Text('Cancel'),
                              onPress: () => Navigator.of(context).pop(),
                            ),
                            FButton(
                              variant: .destructive,
                              child: const Text('Continue'),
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
                                  await ref
                                      .read(
                                        SharedResources
                                            .transferNotifierProvider.notifier,
                                      )
                                      .approveTransfer(
                                        widget.transferId!,
                                      );
                                  ref.invalidate(SharedResources.inventoryNotifierProvider);
                                  context.mounted
                                      ? context.go('/clerk/stock-tracking')
                                      : null;
                                } catch (e) {
                                  if (context.mounted) {
                                    showFToast(
                                      context: context,
                                      title: Text('Processing Error'),
                                      description: Text('Error message: $e'),
                                    );
                                  }
                                  debugPrint(
                                    'Error occurred while trying to process response: $e',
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
                      ),
                      child: Text(
                        'Accept',
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Expanded(
                child: InteractiveDataTable<TransferredItem>(
                  items: widget.transferredItems,
                  columns: [
                    InteractiveTableColumn(
                      title: 'Description',
                      builder: (p) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                        products
                            .firstWhere((element) => element.id == p.productId)
                            .name,
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      )),
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Quantity Transferred',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          p.quantity.toString(),
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Item(s) Status',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          p.itemStatus,
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
