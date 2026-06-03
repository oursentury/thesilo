import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/transfers/transfer_models/stock_transfer_model.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class CompanyStockTransfers extends ConsumerStatefulWidget {
  const CompanyStockTransfers({super.key});

  @override
  ConsumerState<CompanyStockTransfers> createState() =>
      _CompanyTransfersState();
}

class _CompanyTransfersState extends ConsumerState<CompanyStockTransfers>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
  final ScrollController _scrollController = ScrollController();
  String searchQuery = "";

  final _startController = FDateFieldController();
  DateTime endDate = DateTime.now();
  late final _endController = FDateFieldController(
    date: endDate,
  );
  final FSelectController<Location> _locationController = FSelectController(
    toggleable: true,
  );
  String currentLocationId = '';

  @override
  void initState() {
    super.initState();
    _popoverController = FPopoverController(vsync: this);
  }

  @override
  void dispose() {
    _popoverController?.dispose();
    _startController.dispose();
    _endController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final profilesAsync = ref.watch(SharedResources.profilesNotifierProvider);
    final stockTransfersAsync = ref.watch(
      SharedResources.stockTransferNotifierProvider,
    );

    return locationsAsync.when(
      loading: () => LockedThread(),
      error: (_, __) => LockedThread(),
      data: (locations) {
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
                            'Stock Transfers',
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
                      child: FSelect<Location>.search(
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
                    SizedBox(
                      width: 300,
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
                                .read(
                                  SharedResources
                                      .threadActivityProvider
                                      .notifier,
                                )
                                .state =
                            true;
                        setState(() {
                          ref.invalidate(
                            SharedResources.transferNotifierProvider,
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
                  ],
                ),
              ),)),
              Expanded(
                child: stockTransfersAsync.when(
                  loading: () => LockedThread(),
                  error: (error, stack) =>
                      Center(child: Text('Stock Transfers Error: $error')),
                  data: (transfers) {
                    return profilesAsync.when(
                      loading: () => LockedThread(),
                      error: (error, stack) =>
                          Center(child: Text('Profiles Error: $error')),
                      data: (profileList) {
                        final startDate = _startController.value;
                        final entries = transfers.where((item) {
                          if (startDate != null &&
                              item.completedAt.isBefore(startDate))
                            return false;
                          if (item.completedAt.isAfter(
                            endDate.add(const Duration(days: 1)),
                          ))
                            return false;
                          if (currentLocationId.isNotEmpty &&
                              item.fromBranchId != currentLocationId &&
                              item.toBranchId != currentLocationId)
                            return false;

                          final matchesSearch = item.transferNumber
                              .toLowerCase()
                              .contains(searchQuery.toLowerCase());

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
                                      context.go(
                                        '/clerk/pending-transfers/generate-note',
                                      );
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
                                        '/admin/transfers/transferred-items/${transfer.transferNumber}',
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
                                    profileList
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
                                    profileList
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
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
