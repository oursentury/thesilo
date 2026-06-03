import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/default_dash/shell_contents/customers/persistent_forms/add_customer.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/customers/customer_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class Customers extends ConsumerStatefulWidget {
  final String? customerName;
  const Customers({super.key, this.customerName});

  @override
  ConsumerState<Customers> createState() => _CustomersState();
}

class _CustomersState extends ConsumerState<Customers>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
  String searchQuery = "";
  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: "${SharedResources.managerCompanySetting!.reportingCurrency} ",
  );
  final TextEditingController _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    searchQuery = searchQuery.isNotEmpty
        ? searchQuery
        : widget.customerName ?? "";
    _searchController.text = searchQuery;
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
    final customersAsync = ref.watch(SharedResources.customerNotifierProvider);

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
                        'Customers',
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
                  width: 450,
                  child: FTextField(
                    hint: 'Search customer by name, email or phone...',
                    control: FTextFieldControl.managed(
                      controller: _searchController,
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
                              SharedResources.threadActivityProvider.notifier,
                            )
                            .state =
                        true;
                    setState(() {
                      ref.invalidate(SharedResources.customerNotifierProvider);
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
                    builder: (context) => AddCustomerSheet(side: FLayout.rtl),
                  ),
                  child: Icon(FIcons.plus, color: context.theme.colors.primary),
                ),
              ],
            ),
          ),),),
          Expanded(
            child: customersAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) =>
                  Center(child: Text('Customer Retrieval Error: $error')),
              data: (customers) {
                final entries = customers.where((item) {
                  final matchesSearch =
                      item.name.toLowerCase().contains(
                        searchQuery.toLowerCase(),
                      ) ||
                      item.email != null &&
                          item.email!.toLowerCase().contains(
                            searchQuery.toLowerCase(),
                          ) ||
                      item.phone != null &&
                          item.phone!.toLowerCase().contains(
                            searchQuery.toLowerCase(),
                          );

                  return matchesSearch;
                }).toList();
                if (customers.isEmpty) {
                  return Center(
                    child: Column(
                      spacing: 10,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'No customer found.',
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
                              'Create Customer',
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.extension<Accent>().color,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return InteractiveDataTable<Customer>(
                  items: entries,
                  actionsBuilder: (customer) => FPopoverMenu(
                    control: FPopoverControl.managed(),
                    menu: [
                      FItemGroup(
                        children: [
                          FItem(
                            title: Text('Update Customer Info'),
                            onPress: () {},
                          ),
                        ],
                      ),
                      FItemGroup(
                        children: [
                          FItem(
                            title: Text('View Customer History'),
                            onPress: () {
                              _popoverController!.hide();
                              context.push(
                                extra: customer,
                                '/clerk/customers/customer-history/${customer.id}',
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
                      title: 'Customer Name',
                      builder: (p) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          p.name,
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Customer Mail',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            p.email ?? '-',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                      flex: 1,
                    ),
                    InteractiveTableColumn(
                      title: 'Customer Phone',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            p.phone ?? '-',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                      flex: 1,
                    ),
                    InteractiveTableColumn(
                      title: 'Customer Address',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            p.address ?? '-',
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
                      title: 'Total Visits',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            p.totalSalesCount.toString(),
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                      flex: 1,
                    ),
                    InteractiveTableColumn(
                      title: 'Total Value Spent',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            formatter.format(p.totalValueSpent),
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        );
                      },
                      flex: 1,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
