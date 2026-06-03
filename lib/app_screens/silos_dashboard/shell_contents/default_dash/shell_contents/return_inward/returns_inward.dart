import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/return_inward/persistent_forms/return_inward.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:collection/collection.dart';
import 'package:thesilo/data_services/return_inward/return_inward_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class ReturnsInward extends ConsumerStatefulWidget {
  const ReturnsInward({super.key});

  @override
  ConsumerState<ReturnsInward> createState() => _ReturnsInwardState();
}

class _ReturnsInwardState extends ConsumerState<ReturnsInward>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
  final formatter = NumberFormat.currency(locale: 'en_US', symbol: "${SharedResources.managerCompanySetting!.reportingCurrency} ");
  final _startController = FDateFieldController();
  DateTime endDate = DateTime.now();
  late final _endController = FDateFieldController(
    date: endDate,
  );
  String searchQuery = '';
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _popoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _popoverController?.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final salesAsync = ref.read(
      SharedResources.salesByLocationNotifierProvider,
    );
    final returnInwardsAsync = ref.watch(
      SharedResources.returnInwardNotifierProvider,
    );

    return salesAsync.when(
      loading: () => LockedThread(),
      error: (error, stack) => Center(child: Text('Sales Error: $error')),
      data: (sales) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          color: context.theme.colors.background,
          alignment: Alignment.center,
          child: Column(
            spacing: 30,
            children: [
            RawScrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: SingleChildScrollView(
                controller: _scrollController,
                primary: false,
                scrollDirection: Axis.horizontal,
                child: Row(
                  spacing: 10,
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
                          child: Text(SharedResources.managerLocation!.name),
                        ),
                        FBreadcrumbItem(
                          current: true,
                          onPress: null,
                          child: Text('Returns Inward', style: context.theme.typography.sm
                              .copyWith(
                                color: context.theme
                                    .extension<Accent>()
                                    .color,
                                fontWeight: FontWeight.w500,
                              ),),
                        ),
                      ],
                    ),

                    SizedBox(
                      width: 200,
                      child: FDateField(
                        control: FDateFieldControl.managed(
                          controller: _startController,
                          onChange: (value) {
                            setState(() {
                            });
                          },
                        ),
                      ),
                    ),
                    Text(
                      "to",
                      style: context.theme.typography.sm.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(
                      width: 200,
                      child: FDateField(
                        control: FDateFieldControl.managed(
                          controller: _endController,
                          onChange: (value) {
                            setState(() {});
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FButton.icon(
                      onPress: () {
                        ref
                                .read(
                                  SharedResources.threadActivityProvider.notifier,
                                )
                                .state =
                            true;
                        setState(() {
                          ref.invalidate(
                            SharedResources.returnInwardNotifierProvider,
                          );
                        });
                        ref
                                .read(
                                  SharedResources.threadActivityProvider.notifier,
                                )
                                .state =
                            false;
                      },
                      child: Icon(
                        FIcons.refreshCw,
                        color: context.theme.colors.primary,
                      ),
                    ),
                    FButton.icon(
                      onPress: () => showFSheet(
                        context: context,
                        side: FLayout.rtl,
                        builder: (context) =>
                            ReturnInwardSheet(side: FLayout.rtl, sales: sales),
                      ),
                      child: Icon(
                        FIcons.plus,
                        color: context.theme.colors.primary,
                      ),
                    ),
                  ],
                ),
              ),),
              Expanded(
                child: returnInwardsAsync.when(
                  loading: () => LockedThread(),
                  error: (error, stack) =>
                      Center(child: Text('Returns Inward Error: $error')),
                  data: (returns) {
                    debugPrint('returns: ${returns.first.originalOrderId}');

                    final startDate = _startController.value;
                    final entries = returns.where((item) {
                      if (startDate != null && item.createdAt.isBefore(startDate))
                        return false;
                      if (item.createdAt.isAfter(
                        _endController.value == null ?
                        endDate.add(const Duration(days: 1)) :
                        _endController.value!.add(const Duration(days: 1)),
                      ))
                        return false;

                      final matchesSearch =
                          item.customerName.toLowerCase().contains(
                            searchQuery.toLowerCase(),
                          ) ||
                          item.originalOrderId.toLowerCase().contains(
                            searchQuery.toLowerCase(),
                          );

                      return matchesSearch;
                    }).toList();
                    if (entries.isEmpty) {
                      return Center(
                        child: Column(
                          spacing: 10,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'No items have been returned.',
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                              ),
                            ),
                            SizedBox(
                              width: 135,
                              child: FButton(
                                variant: .outline,
                                onPress: () => showFSheet(
                                  context: context,
                                  side: FLayout.rtl,
                                  builder: (context) =>
                                      ReturnInwardSheet(side: FLayout.rtl, sales: sales),
                                ),
                                child: Text(
                                  'Return Item',
                                  style: context.theme.typography.sm.copyWith(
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
                    return InteractiveDataTable<ReturnInward>(
                      items: entries,
                      actionsBuilder: (transfer) => FPopoverMenu(
                        control: FPopoverControl.managed(),
                        menu: [
                          FItemGroup(
                            children: [
                              FItem(
                                title: Text('View Returned Items'),
                                onPress: () {
                                  _popoverController!.hide();
                                  context.push(
                                    extra: transfer.items,
                                    '/clerk/returns-inward/returned-items/${transfer.returnNumber}',
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                        builder: (context, controller, child) => FButton.icon(
                          variant: .ghost,
                          onPress: controller.toggle,
                          child: const Icon(FIcons.ellipsis),
                        ),
                      ),
                      columns: [
                        InteractiveTableColumn(
                          title: 'Return Number',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                            p.returnNumber,
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          )),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Original Invoice',
                          builder: (p) {
                            // Use firstWhereOrNull to prevent the crash
                            final sale = sales.firstWhereOrNull((e) => e.id == p.originalOrderId);

                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                sale?.invoiceNumber ?? p.originalOrderId, // Fallback if null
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
                          title: 'Customer Name',
                          builder: (p) {
                            final sale = sales.firstWhereOrNull((e) => e.id == p.originalOrderId);

                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                sale?.customerNameSnapshot ?? p.customerName,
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
                          title: 'Total Amount Refunded',
                          builder: (p) {
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                              formatter.format(p.totalRefundAmount),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ));
                          },
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Returned At',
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
