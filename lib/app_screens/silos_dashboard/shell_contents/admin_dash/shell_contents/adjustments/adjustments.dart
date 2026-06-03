import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/product_footprint/product_footprint_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class Adjustments extends ConsumerStatefulWidget {
  const Adjustments({super.key});

  @override
  ConsumerState<Adjustments> createState() => _AdjustmentsState();
}

class _AdjustmentsState extends ConsumerState<Adjustments> {
  final _startController = FDateFieldController();
  DateTime endDate = DateTime.now();
  final _scrollController = ScrollController();
  String searchQuery = '';
  final FSelectController<Location> _locationController = FSelectController(toggleable: true);
  String currentLocationId = '';

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _startController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final footprintsAsync = ref.watch(
      SharedResources.companyFootprintNotifierProvider,
    );
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final operatorsAsync = ref.watch(SharedResources.employeesNotifierProvider);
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
                  FBreadcrumbItem(onPress: null, child: const Text('The Silo')),
                  FBreadcrumbItem(
                    current: false,
                    onPress: null,
                    child: Text('Adjustments', style: context.theme.typography.sm
                        .copyWith(
                          color: context.theme
                              .extension<Accent>()
                              .color,
                          fontWeight: FontWeight.w500,
                        ),),
                  ),
                ],
                ),
               const SizedBox(width: 10),
               FButton.icon(
                onPress: () {
                  setState(() {
                    ref.invalidate(
                      SharedResources.companyFootprintNotifierProvider,
                    );
                  });
                },
                child: Icon(
                  FIcons.refreshCw,
                  color: context.theme.colors.primary,
),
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
                  control: FDateFieldControl.lifted(
                    date: endDate,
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
                        : locations.where((l) => l.name.toLowerCase().contains(s.toLowerCase())),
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
                  context.go('/admin/adjustments/adjust-stock');
                },
                child: Icon(FIcons.plus, color: context.theme.colors.primary),
              ),
            ],
          ),
          ),)),
          Expanded(
            child: footprintsAsync.when(
              loading: () => LockedThread(),
              error: (error, stackTrace) =>
                  Center(child: Text(error.toString())),
              data: (footprints) {
                if (footprints.isEmpty) {
                  return Center(child: Text('No Footprints to Track for this Company'));
                }
                return productsAsync.when(
                  loading: () => LockedThread(),
                  error: (error, stackTrace) =>
                      Center(child: Text(error.toString())),
                  data: (products) {
                    return operatorsAsync.when(
                      loading: () => LockedThread(),
                      error: (error, stackTrace) =>
                          Center(child: Text(error.toString())),
                      data: (operators) {
                        return locationsAsync.when(
                          loading: () => LockedThread(),
                          error: (error, stackTrace) =>
                              Center(child: Text(error.toString())),
                          data: (locations) {
                            final startDate = _startController.value;
                            final filteredFootprints = footprints.where((p) {
                              if (startDate != null && p.createdAt.isBefore(startDate)) return false;
                              if (p.createdAt.isAfter(endDate.add(const Duration(days: 1)))) return false;
                              if (currentLocationId.isNotEmpty && p.locationId != currentLocationId) return false;
                              if (searchQuery.isNotEmpty) {
                                final product = products.firstWhere(
                                  (prod) => prod.id == p.productId,
                                  orElse: () => Product.empty(),
                                );
                                final matchesSearch = product.name.toLowerCase().contains(searchQuery) ||
                                    product.skuBase.toLowerCase().contains(searchQuery);
                                if (!matchesSearch) return false;
                              }
                              return true;
                            }).toList();

                            return InteractiveDataTable<ProductFootprint>(
                              items: filteredFootprints,
                              columns: [
                                InteractiveTableColumn(
                                  title: 'Location',
                                  builder: (p) => Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                    locations
                                        .firstWhere(
                                          (element) =>
                                              element.id == p.locationId,
                                              orElse: () => Location.empty()
                                        )
                                        .name,
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  )),
                                  flex: 2,
                                ),
                                InteractiveTableColumn(
                                  title: 'Sku Base',
                                  builder: (p) => Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                    products
                                        .firstWhere(
                                          (element) =>
                                              element.id == p.productId,
                                              orElse: () => Product.empty(),
                                        )
                                        .skuBase,
                                    style: context.theme.typography.sm.copyWith(
                                      color: context.theme.colors.primary,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  )),
                                  flex: 2,
                                ),
                                InteractiveTableColumn(
                                  title: 'Operator',
                                  builder: (p) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                      operators
                                              .firstWhere(
                                                (element) =>
                                                    element.id == p.actorId,
                                                    orElse: () => UserProfile.empty(),
                                              )
                                              .fullName ??
                                          'Unavailable',
                                      style: context.theme.typography.sm
                                          .copyWith(
                                            color: context.theme.colors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ));
                                  },
                                  flex: 2,
                                ),
                                InteractiveTableColumn(
                                  title: 'Operation Type',
                                  builder: (p) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                      p.operationType,
                                      style: context.theme.typography.sm
                                          .copyWith(
                                            color: context.theme.colors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ));
                                  },
                                  flex: 2,
                                ),
                                InteractiveTableColumn(
                                  title: 'Qty Before',
                                  builder: (p) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                      p.quantityBefore.toString(),
                                      style: context.theme.typography.sm
                                          .copyWith(
                                            color: context.theme.colors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ));
                                  },
                                  flex: 1,
                                ),
                                InteractiveTableColumn(
                                  title: 'Qty Change',
                                  builder: (p) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                      p.quantityChange.toString(),
                                      style: context.theme.typography.sm
                                          .copyWith(
                                            color: context.theme.colors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ));
                                  },
                                  flex: 1,
                                ),
                                InteractiveTableColumn(
                                  title: 'Qty After',
                                  builder: (p) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                      p.quantityAfter.toString(),
                                      style: context.theme.typography.sm
                                          .copyWith(
                                            color: context.theme.colors.primary,
                                            fontWeight: FontWeight.w500,
                                          ),
                                    ));
                                  },
                                  flex: 1,
                                ),
                                InteractiveTableColumn(
                                  title: 'Timestamp',
                                  builder: (p) {
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Text(
                                      DateFormat(
                                        'yyyy-MM-dd HH:mm:ss',
                                      ).format(p.createdAt),
                                      style: context.theme.typography.sm
                                          .copyWith(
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
