import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/purchases/purchased_items.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class ViewPurchasedLineItems extends ConsumerStatefulWidget {
  final List<PurchaseOrderItem> purchasedItems;
  final String orderNumber;
  const ViewPurchasedLineItems({
    super.key,
    required this.purchasedItems,
    required this.orderNumber,
  });

  @override
  ConsumerState<ViewPurchasedLineItems> createState() =>
      _ViewLineItemState();
}

class _ViewLineItemState extends ConsumerState<ViewPurchasedLineItems> {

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
                        current: false,
                        onPress: null,
                        child: Text('Purchases'),
                      ),
                      FBreadcrumbItem(
                        current: false,
                        onPress: null,
                        child: Text(widget.orderNumber),
                      ),
                      FBreadcrumbItem(
                        current: true,
                        onPress: null,
                        child: Text('Line Items', style: context.theme.typography.sm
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
                child: InteractiveDataTable<PurchaseOrderItem>(
                  items: widget.purchasedItems,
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
                      title: 'Quantity Expected',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                          p.qtyOrdered.toString(),
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Quantity Received',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            p.qtyReceived.toString(),
                            style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Expected Total Cost',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            formatter.format(p.expectedTotal),
                            style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ));
                      },
                      flex: 2,
                    ),
                    InteractiveTableColumn(
                      title: 'Actual Total Cost',
                      builder: (p) {
                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            formatter.format(p.actualTotal),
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
