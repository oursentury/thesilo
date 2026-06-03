import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class Suppliers extends ConsumerStatefulWidget {
  const Suppliers({super.key});

  @override
  ConsumerState<Suppliers> createState() => _SuppliersState();
}

class _SuppliersState extends ConsumerState<Suppliers>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
  String searchQuery = '';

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
    final suppliersAsync = ref.watch(SharedResources.suppliersNotifierProvider);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
      color: context.theme.colors.background,
      alignment: Alignment.center,
      child: Column(
        spacing: 30,
        children: [
          SingleChildScrollView(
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
                      current: true,
                      onPress: null,
                      child: Text(
                        'Suppliers',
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
                  width: 300,
                  child: FTextField(
                    hint: 'Search suppliers...',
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
                    setState(() {
                      ref.invalidate(SharedResources.suppliersNotifierProvider);
                    });
                  },
                  child: Icon(
                    FIcons.refreshCw,
                    color: context.theme.colors.primary,
                  ),
                ),
                FButton.icon(
                  onPress: () {
                    context.go('/admin/suppliers/add-supplier');
                  },
                  child: Icon(FIcons.plus, color: context.theme.colors.primary),
                ),
              ],
            ),
          ),
                Expanded(
                  child: suppliersAsync.when(
                    loading: () => LockedThread(),
                    error: (error, stack) =>
                        Center(child: Text('Error: $error')),
                    data: (suppliers) {
                      if (suppliers.isEmpty) {
                        return const Center(child: Text('No Suppliers found'));
                      }
                      return InteractiveDataTable<Supplier>(
                        items: suppliers,
                        actionsBuilder: (location) => FPopoverMenu(
                          control: FPopoverControl.managed(),
                          menu: [
                            FItemGroup(
                              children: [
                                FItem(title: Text('Disable Supplier')),
                              ],
                            ),
                            FItemGroup(
                              children: [FItem(title: Text('Update Supplier'))],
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
                            title: 'Name',
                            builder: (l) => Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                l.name,
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            flex: 1,
                          ),
                          InteractiveTableColumn(
                            title: 'Address',
                            builder: (l) => Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                (l.address == null || l.address!.isEmpty)
                                    ? 'N/A'
                                    : l.address!,
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            flex: 2,
                          ),
                          InteractiveTableColumn(
                            title: 'Contact Name',
                            builder: (l) => Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                (l.contactName == null ||
                                        l.contactName!.isEmpty)
                                    ? 'N/A'
                                    : l.contactName!,
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            flex: 1,
                          ),
                          InteractiveTableColumn(
                            title: 'Phone',
                            builder: (l) {
                              return Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  (l.phone == null || l.phone!.isEmpty)
                                      ? 'N/A'
                                      : l.phone!,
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
                            title: 'Email',
                            builder: (l) => Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                (l.email == null || l.email!.isEmpty)
                                    ? 'N/A'
                                    : l.email!,
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            flex: 1,
                          ),
                          InteractiveTableColumn(
                            title: 'Category',
                            builder: (l) => Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                l.category ?? 'N/A',
                                style: context.theme.typography.sm.copyWith(
                                  color: context.theme.colors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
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
