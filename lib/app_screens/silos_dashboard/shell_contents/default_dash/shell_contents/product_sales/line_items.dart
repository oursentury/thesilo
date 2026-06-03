import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/product_sales/sold_items/sold_item_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class ViewLineItems extends ConsumerStatefulWidget {
  final List<SoldItem> soldItems;
  final String invoiceNumber;
  const ViewLineItems({
    super.key,
    required this.soldItems,
    required this.invoiceNumber,
  });

  @override
  ConsumerState<ViewLineItems> createState() =>
      _ViewLineItemState();
}

class _ViewLineItemState extends ConsumerState<ViewLineItems> {

  final formatter = NumberFormat.currency(locale: 'en_US', symbol: "${SharedResources.managerCompanySetting!.reportingCurrency} ");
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
                        child: Text('Sales'),
                      ),
                      FBreadcrumbItem(
                        current: false,
                        onPress: null,
                        child: Text(widget.invoiceNumber),
                      ),
                      FBreadcrumbItem(
                        current: true,
                        onPress: null,
                        child: Text('Sold Items', style: context.theme.typography.sm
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
                child: InteractiveDataTable<SoldItem>(
                  items: widget.soldItems,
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
                      title: 'Quantity Sold',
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
                      title: 'Unit Price',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          formatter.format(p.unitPrice),
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Tax Rate',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          p.taxRate.toString(),
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Discount',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          p.discount.toString(),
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
