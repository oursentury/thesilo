import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/return_outward/persistent_forms/return_outward.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/return_outward/return_outward_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class ReturnsOutward extends ConsumerStatefulWidget {
  const ReturnsOutward({super.key});

  @override
  ConsumerState<ReturnsOutward> createState() => _ReturnsOutwardState();
}

class _ReturnsOutwardState extends ConsumerState<ReturnsOutward>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: "${SharedResources.managerCompanySetting!.reportingCurrency} ",
  );

  final _startController = FDateFieldController();
  DateTime endDate = DateTime.now();
  late final _endController = FDateFieldController(
    date: endDate,
  );
  String searchQuery = '';
  final FSelectController<Location> _locationController = FSelectController(
    toggleable: true,
  );
  String currentLocationId = '';
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _popoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _popoverController?.dispose();
    _startController.dispose();
    _locationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final purchaseAsync = ref.read(SharedResources.purchasesNotifierProvider);
    final returnOutwardsAsync = ref.watch(
      SharedResources.returnOutwardsNotifierProvider,
    );
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);

    return purchaseAsync.when(
      loading: () => LockedThread(),
      error: (error, stack) =>
          Center(child: Text('Purchase Retrieval Error: $error')),
      data: (purchases) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          color: context.theme.colors.background,
          alignment: Alignment.center,
          child: Column(
            spacing: 30,
            children: [
            SizedBox(
              width: double.infinity, // Ensure it takes full width
              child:RawScrollbar(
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
                          child: Text(SharedResources.managerCompany!.name),
                        ),
                        FBreadcrumbItem(
                          current: true,
                          onPress: null,
                          child: Text(
                            'Returns Outward',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.extension<Accent>().color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 200,
                      child: FDateField(
                        control: FDateFieldControl.managed(
                          controller: _startController,
                          onChange: (value) {
                            setState(() {});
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
                    SizedBox(
                      width: 300,
                      child: locationsAsync.when(
                        loading: () => const SizedBox(),
                        error: (_, __) => const SizedBox(),
                        data: (locations) => FSelect<Location>.search(
                          items: {for (final loc in locations) loc.name: loc},
                          control: FSelectControl.managed(
                            controller: _locationController,
                            onChange: (value) {
                              setState(() {
                                currentLocationId = value?.id ?? '';
                              });
                            },
                          ),
                          onReset: () {
                            setState(() {
                              currentLocationId = '';
                            });
                          },
                          filter: (s) => s.isEmpty
                              ? locations
                              : locations.where(
                                  (l) => l.name.toLowerCase().contains(
                                    s.toLowerCase(),
                                  ),
                                ),
                          hint: 'Filter by location',
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 250,
                      child: FTextField(
                        hint: 'Search...',
                        control: FTextFieldControl.managed(
                          onChange: (value) {
                            setState(() {
                              searchQuery = value.text.toLowerCase();
                            });
                          },
                        ),
                      ),
                    ),
                    FButton.icon(
                      onPress: () {
                        ref
                                .read(
                                  SharedResources
                                      .threadActivityProvider
                                      .notifier,
                                )
                                .state =
                            true;
                        setState(() {
                          ref.invalidate(
                            SharedResources.returnOutwardsNotifierProvider,
                          );
                        });
                        ref
                                .read(
                                  SharedResources
                                      .threadActivityProvider
                                      .notifier,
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
                        builder: (context) => ReturnOutwardSheet(
                          side: FLayout.rtl,
                          purchases: purchases,
                        ),
                      ),
                      child: Icon(
                        FIcons.plus,
                        color: context.theme.colors.primary,
                      ),
                    ),
                  ],
                ),
              ),)),
              Expanded(
                child: locationsAsync.when(
                  loading: () => LockedThread(),
                  error: (_, __) => LockedThread(),
                  data: (_) {
                    return returnOutwardsAsync.when(
                      loading: () => LockedThread(),
                      error: (error, stack) =>
                          Center(child: Text('Returns Outwards Error: $error')),
                      data: (returns) {
                        final startDate = _startController.value;
                        final filteredReturns = returns.where((r) {
                          if (startDate != null &&
                              r.createdAt.isAfter(startDate))
                            return false;
                          if (r.createdAt.isBefore(
                            _endController.value == null
                                ? endDate.add(const Duration(days: 1))
                                : _endController.value!.add(const Duration(days: 1)),
                          ))
                            return false;
                          if (currentLocationId.isNotEmpty &&
                              r.locationId != currentLocationId)
                            return false;
                          if (searchQuery.isNotEmpty) {
                            final matchesSearch =
                                r.id.toLowerCase().contains(searchQuery) ||
                                r.supplierName.toLowerCase().contains(
                                  searchQuery,
                                );
                            if (!matchesSearch) return false;
                          }
                          return true;
                        }).toList();

                        if (filteredReturns.isEmpty) {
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
                                      builder: (context) => ReturnOutwardSheet(
                                        side: FLayout.rtl,
                                        purchases: purchases,
                                      ),
                                    ),
                                    child: Text(
                                      'Return Item',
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
                        return InteractiveDataTable<ReturnOutward>(
                          items: filteredReturns,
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
                            builder: (context, controller, child) =>
                                FButton.icon(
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
                                ),
                              ),
                              flex: 2,
                            ),
                            InteractiveTableColumn(
                              title: 'Original Order',
                              builder: (p) {
                                return purchases.contains(
                                      purchases.firstWhere(
                                        (element) =>
                                            element.id == p.originalPoId,
                                      ),
                                    )
                                    ? Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          purchases
                                              .firstWhere(
                                                (element) =>
                                                    element.id ==
                                                    p.originalPoId,
                                              )
                                              .invoiceNumber!,
                                          style: context.theme.typography.sm
                                              .copyWith(
                                                color: context
                                                    .theme
                                                    .colors
                                                    .primary,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      )
                                    : Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Text(
                                          p.originalPoId.toString(),
                                          style: context.theme.typography.sm
                                              .copyWith(
                                                color: context
                                                    .theme
                                                    .colors
                                                    .primary,
                                                fontWeight: FontWeight.w500,
                                              ),
                                        ),
                                      );
                              },
                              flex: 2,
                            ),
                            InteractiveTableColumn(
                              title: 'Supplier Name',
                              builder: (p) {
                                return Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    p.supplierName,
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
                                    formatter.format(p.totalDebitAmount),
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
