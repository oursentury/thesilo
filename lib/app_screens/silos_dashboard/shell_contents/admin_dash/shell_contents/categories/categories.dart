import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/categories/category_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class Categories extends ConsumerStatefulWidget {
  const Categories({super.key});

  @override
  ConsumerState<Categories> createState() => _CategoriesState();
}

class _CategoriesState extends ConsumerState<Categories>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
  final _scrollController = ScrollController();
  String searchQuery = '';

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
    final categoriesAsync = ref.watch(
      SharedResources.productCategoryNotifierProvider,
    );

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
                          'Categories',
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
                    width: 400,
                    child: FTextField(
                      hint: 'Search name or model...',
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
                      setState(() {
                        ref.invalidate(
                          SharedResources.productCategoryNotifierProvider,
                        );
                      });
                    },
                    child: Icon(
                      FIcons.refreshCw,
                      color: context.theme.colors.primary,
                    ),
                  ),
                  FButton.icon(
                    onPress: () {
                      context.go('/admin/categories/create');
                    },
                    child: Icon(
                      FIcons.plus,
                      color: context.theme.colors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: categoriesAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (categories) {
                final filteredCategories = categories.where((category) {
                  return category.name.toLowerCase().contains(searchQuery.toLowerCase());
                }).toList();
                if (filteredCategories.isEmpty) {
                  return const Center(child: Text('No categories found'));
                }
                return InteractiveDataTable<ProductCategory>(
                  items: filteredCategories,
                  actionsBuilder: (category) => FPopoverMenu(
                    control: FPopoverControl.managed(),
                    menu: [
                      FItemGroup(
                        children: [
                          FItem(
                            title: const Text('Update Metadata'),
                            onPress: () {
                              _popoverController!.hide();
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
                      title: 'Parent Category',
                      builder: (category) {
                        final parentCategory = categories.firstWhere(
                          (parent) => parent.id == category.parentId,
                          orElse: () => ProductCategory.empty(),
                        );
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          parentCategory.name == '' ? 'No Parent' : parentCategory.name,
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Name',
                      builder: (category) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                        category.name,
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      )),
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Description',
                      builder: (category) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                        category.description == null ? 'N/A' : (category.description == '' ? 'N/A' : category.description!),
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      )),
                      flex: 3,
                    ),
                    InteractiveTableColumn(
                      title: 'Sort Order',
                      builder: (category) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                        category.sortOrder.toString(),
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      )),
                      flex: 1,
                    ),
                    InteractiveTableColumn(
                      title: 'Is Active?',
                      builder: (category) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                        category.isActive.toString().toUpperCase(),
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      )),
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
