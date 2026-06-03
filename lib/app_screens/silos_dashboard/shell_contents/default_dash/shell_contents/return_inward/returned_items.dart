import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/return_inward/returned_item_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class ViewReturnedItems extends ConsumerStatefulWidget {
  final List<ReturnedItem> returnedItems;
  final String returnNumber;
  const ViewReturnedItems({
    super.key,
    required this.returnedItems,
    required this.returnNumber,
  });

  @override
  ConsumerState<ViewReturnedItems> createState() =>
      _ViewReturnItemsState();
}

class _ViewReturnItemsState extends ConsumerState<ViewReturnedItems> {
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
                        child: Text(SharedResources.managerLocation!.name),
                      ),
                      FBreadcrumbItem(
                        current: false,
                        onPress: null,
                        child: Text('Returns Inward'),
                      ),
                      FBreadcrumbItem(
                        current: false,
                        onPress: null,
                        child: Text(widget.returnNumber),
                      ),
                      FBreadcrumbItem(
                        current: true,
                        onPress: null,
                        child: Text('Returned Items', style: context.theme.typography.sm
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
                ],
              ),
              Expanded(
                child: InteractiveDataTable<ReturnedItem>(
                  items: widget.returnedItems,
                  columns: [
                    InteractiveTableColumn(
                      title: 'Sku Base',
                      builder: (p) => Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                        products
                            .firstWhere((element) => element.id == p.productId)
                            .skuBase,
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      )),
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Quantity Returned',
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
                      title: 'Item Condition',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          p.condition.toString(),
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Reason For Return',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          p.reason.toString(),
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
