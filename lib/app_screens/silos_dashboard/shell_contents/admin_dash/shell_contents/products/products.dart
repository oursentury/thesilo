import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:intl/intl.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class Products extends ConsumerStatefulWidget {
  const Products({super.key});

  @override
  ConsumerState<Products> createState() => _ProductListState();
}

class _ProductListState extends ConsumerState<Products>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  FPopoverController? _popoverController;
  final _newProductPriceController = TextEditingController();

  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: "${SharedResources.managerCompanySetting!.reportingCurrency} ",
  );
  String searchQuery = '';
  bool isUpdating = false;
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
    final productsAsync = ref.watch(SharedResources.productsNotifierProvider);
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
                          'Products',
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
                          SharedResources.productsNotifierProvider,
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
                      context.go('/admin/products/create');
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
            child: productsAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (productsPulled) {
                List<Product> products = productsPulled
                    .where(
                      (e) => e.name.toLowerCase().contains(
                        searchQuery.toLowerCase(),
                      ),
                    )
                    .toList();
                if (products.isEmpty) {
                  products = productsPulled
                      .where(
                        (e) => e.skuBase.toLowerCase().contains(
                          searchQuery.toLowerCase(),
                        ),
                      )
                      .toList();
                }
                if (products.isEmpty) {
                  return const Center(child: Text('No products found'));
                }
                return categoriesAsync.when(
                  loading: () => LockedThread(),
                  error: (error, stack) => Center(child: Text('Error: $error')),
                  data: (categories) {
                    if (categories.isEmpty) {
                      return const Center(child: Text('No categories found'));
                    }
                    return InteractiveDataTable<Product>(
                      items: products,
                      actionsBuilder: (product) => FPopoverMenu(
                        control: FPopoverControl.managed(),
                        menu: [
                          FItemGroup(
                            children: [
                              FItem(
                                title: const Text('Update Metadata'),
                                onPress: () => showFDialog(
                                  context: context,
                                  builder: (context, style, animation) => FDialog(
                                    style: style,
                                    animation: animation,
                                    direction: .vertical,
                                    title: const Text('Update Company Cost'),
                                    body: Form(
                                      key: _formKey,
                                      child: IntrinsicHeight(
                                        child: Column(
                                          spacing: 20,
                                          children: [
                                            SizedBox(height: 10),
                                            SizedBox(
                                              width: 500,
                                              child: FTextFormField(
                                                control: FTextFieldControl.managed(
                                                  controller:
                                                      _newProductPriceController,
                                                ),
                                                label: Text(
                                                  'New Product Price:',
                                                ),
                                                hint: 'e.g. 70,000',
                                                description: Text(
                                                  'Cost price per unit as per the supplier\'s invoice or price list. This overrides the average setting set in company inverory management.',
                                                ),
                                                autovalidateMode:
                                                    AutovalidateMode.onUnfocus,
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return 'Please enter a valid cost price per unit';
                                                  }
                                                  if (double.tryParse(
                                                        value.replaceAll(
                                                          ',',
                                                          '',
                                                        ),
                                                      ) ==
                                                      null) {
                                                    return 'Please enter a valid price';
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    actions: [
                                      FButton(
                                        variant: .outline,
                                        child: const Text('Cancel'),
                                        onPress: () =>
                                            Navigator.of(context).pop(),
                                      ),
                                      FButton(
                                        onPress: isUpdating
                                            ? null
                                            : () async {
                                                try {
                                                  double companyCost = 0.0;
                                                  companyCost = double.parse(
                                                    _newProductPriceController
                                                        .text
                                                        .replaceAll(',', ''),
                                                  );
                                                  final updatedProduct = product
                                                      .copyWith(
                                                        costPrice: companyCost,
                                                      );
                                                  await ref
                                                      .read(
                                                        SharedResources
                                                            .productRepositoryProvider,
                                                      )
                                                      .upsertProduct(
                                                        updatedProduct,
                                                      );
                                                  ref.invalidate(
                                                    SharedResources
                                                        .productRepositoryProvider,
                                                  );
                                                  if (context.mounted) {
                                                    Navigator.of(context).pop();
                                                  }
                                                } catch (e) {
                                                  if (context.mounted) {
                                                    showFToast(
                                                      context: context,
                                                      title: Text(
                                                        'Update Error',
                                                      ),
                                                      description: Text(
                                                        'Error message: $e',
                                                      ),
                                                    );
                                                  }
                                                  debugPrint(
                                                    'Error occurred while trying to update product: $e',
                                                  );
                                                }
                                              },
                                        child: !isUpdating
                                            ? const Text('Update')
                                            : const FCircularProgress(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                          FItemGroup(
                            children: [
                              FItem(
                                title: Text("Deactivate"),
                                onPress: () {
                                  if (product.isActive == true) {
                                    ref.read(SharedResources.productRepositoryProvider).upsertProduct(product.copyWith(isActive: false));
                                  }
                                },
                              ),
                              if(product.isActive == false)
                                FItem(
                                  title: Text("Activate"),
                                  onPress: () {
                                    if (product.isActive == false) {
                                      ref.read(SharedResources.productRepositoryProvider).upsertProduct(product.copyWith(isActive: true));
                                    }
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
                          title: 'Name',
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
                          flex: 3,
                        ),
                        InteractiveTableColumn(
                          title: 'SKU Base',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.skuBase,
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Image',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SizedBox(
                              width: 30,
                              child: Row(
                                children: [
                                  FButton.icon(
                                    variant: .ghost,
                                    onPress: () {
                                      // Handle image button press
                                    },
                                    child: Icon(
                                      FIcons.image,
                                      color: context.theme.colors.primary,
                                    ),
                                  ),
                                  Expanded(child: Container()),
                                ],
                              ),
                            ),
                          ),
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Unit Price + VAT',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              formatter.format(p.unitPrice),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Company Cost Price',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              formatter.format(p.costPrice),
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Is Active',
                          builder: (p) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              p.isActive ? 'Yes' : 'No',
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
