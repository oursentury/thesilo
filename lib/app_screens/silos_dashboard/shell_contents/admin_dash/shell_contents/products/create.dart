import 'package:flutter/widgets.dart';
import 'package:flutter/material.dart' show CircularProgressIndicator;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/silos_dashboard/shell_contents/admin_dash/shell_contents/categories/create.dart';
import 'package:thesilo/custom_widgets/loading_widget.dart';
import 'package:thesilo/data_services/categories/category_model.dart';
import 'package:thesilo/data_services/products/product_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/shared_notifiers.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

class CreateProduct extends ConsumerStatefulWidget {
  const CreateProduct({super.key});

  @override
  ConsumerState<CreateProduct> createState() => _CreateProductState();
}

class _CreateProductState extends ConsumerState<CreateProduct> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _slugController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final FSelectController<ProductCategory> _categoryController =
      FSelectController();
  final TextEditingController _skuBaseController = TextEditingController();
  final TextEditingController _unitOfMeasurementController =
      TextEditingController();
  final TextEditingController _unitPriceController = TextEditingController();
  final TextEditingController _taxRateController = TextEditingController();
  final TextEditingController _costPriceController = TextEditingController();
  final String _productId = Uuid().v4();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    _skuBaseController.dispose();
    _unitOfMeasurementController.dispose();
    _unitPriceController.dispose();
    _taxRateController.dispose();
    _costPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(
      SharedResources.productCategoryNotifierProvider,
    );

    return Form(
      key: _formKey,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 18),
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
                      onPress: () {
                        context.pop();
                      },
                      child: const Text('Products'),
                    ),
                    FBreadcrumbItem(
                      current: true,
                      onPress: null,
                      child: Text(
                        'Create',
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.extension<Accent>().color,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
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
                    color: context.theme.colors.destructive,
                  ),
                ),
              ],
            ),
            Expanded(
              child: Row(
                spacing: 10,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsetsGeometry.only(bottom: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.theme.colors.border,
                          borderRadius: BorderRadius.all(Radius.circular(7)),
                        ),
                        child: Center(
                          child: Text(
                            'Nothing to display here.',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Container(
                    alignment: Alignment.center,
                    height: double.infinity,
                    width: 658,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        SingleChildScrollView(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 24,
                            children: [
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _nameController,
                                    onChange: (value) {
                                      _slugController.text = value.text.trim();
                                      _slugController.text = value.text
                                          .toLowerCase()
                                          .replaceAll(' ', '-');
                                    },
                                  ),
                                  onEditingComplete: () {
                                    _nameController.text = _nameController.text
                                        .trim();
                                    _nameController.text = _nameController.text
                                        .toUpperCase();
                                  },
                                  label: Text('Product Name'),
                                  hint: 'e.g. Thermocool 100L Deep Freezer',
                                  description: Text(
                                    'This data cannot be changed after creation',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Product name is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _slugController,
                                  ),
                                  label: Text('Slug [Generated]'),
                                  enabled: false,
                                  hint: 'e.g. thermocool-100-white',
                                  description: Text(
                                    'Web friendly identifier for the product. Is unique, Automatically generated from product name, and cannot be changed after creation.',
                                  ),
                                  onEditingComplete: () {
                                    _slugController.text = _slugController.text
                                        .trim();
                                    _slugController.text = createSlug(
                                      _slugController.text,
                                    );
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Product slug is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _unitOfMeasurementController,
                                  ),
                                  label: Text('Unit of Measurement'),
                                  hint: 'e.g. Liter(s)',
                                  description: Text(
                                    'This data cannot be changed after creation',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Unit of Measurement is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: Row(
                                  spacing: 10,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      width: 195,
                                      child: FTextFormField(
                                        control: FTextFieldControl.managed(
                                          controller: _unitPriceController,
                                        ),
                                        label: Text('Unit Price + VAT (₦)'),
                                        hint: 'e.g 50,000',
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Unit price is required';
                                          }
                                          if (double.tryParse(
                                                value.trim().replaceAll(
                                                  ',',
                                                  '',
                                                ),
                                              ) ==
                                              null) {
                                            return 'Invalid unit price';
                                          }
                                          if (double.parse(
                                                value.trim().replaceAll(
                                                  ',',
                                                  '',
                                                ),
                                              ) <
                                              0) {
                                            return 'Unit price cannot be negative';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    SizedBox(
                                      width: 195,
                                      child: FTextFormField(
                                        control: FTextFieldControl.managed(
                                          controller: _costPriceController,
                                        ),
                                        label: Text('Company Cost Price (₦)'),
                                        hint: 'e.g 70,000',
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'Cost price is required';
                                          }
                                          if (double.tryParse(
                                                value.trim().replaceAll(
                                                  ',',
                                                  '',
                                                ),
                                              ) ==
                                              null) {
                                            return 'Invalid cost price';
                                          }
                                          if (double.parse(
                                                value.trim().replaceAll(
                                                  ',',
                                                  '',
                                                ),
                                              ) <
                                              0) {
                                            return 'Cost price cannot be negative';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _taxRateController,
                                  ),
                                  label: Text('Input Tax Rate(%)'),
                                  hint: 'e.g. 7.5',
                                  description: Text(
                                    'This is the tax rate applied to the product at purchase.',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Tax rate is required, if none set to 0.0';
                                    }
                                    if (double.tryParse(value) == null) {
                                      return 'Tax rate must be a valid number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _skuBaseController,
                                  ),
                                  label: Text('Sku Base'),
                                  hint: 'e.g. ABC123',
                                  description: Text(
                                    'This data cannot be changed after creation.',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Sku Base is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: categoriesAsync.when(
                                  loading: () => LoadingWidget(),
                                  error: (error, stack) =>
                                      Center(child: Text('Error: $error')),
                                  data: (categories) {
                                    final sortedCategories = categories
                                        .where((e) => e.sortOrder % 10 != 0)
                                        .toList();
                                    return FSelect<ProductCategory>.search(
                                      control: FSelectControl.managed(
                                        controller: _categoryController,
                                      ),
                                      label: Text('Category'),
                                      description: Text(
                                        'This will be used for advanced filtered queries.',
                                      ),
                                      validator: (value) {
                                        if (_categoryController.value == null) {
                                          return 'Please select a category or create one';
                                        }
                                        return null;
                                      },
                                      filter: (query) => sortedCategories.where(
                                        (e) => e.name.toLowerCase().contains(
                                          query.toLowerCase(),
                                        ),
                                      ),
                                      items: {
                                        for (final category in sortedCategories)
                                          category.name: category,
                                      },
                                    );
                                  },
                                ),
                              ),
                              SizedBox(height: 110),
                            ],
                          ),
                        ),
                        Container(
                          color: context.theme.colors.background,
                          width: 400,
                          height: 100,
                          child: Row(
                            spacing: 10,
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              FButton(
                                variant: .outline,
                                onPress: () {
                                  setState(() {
                                    ref.invalidate(
                                      SharedResources
                                          .productCategoryNotifierProvider,
                                    );
                                  });
                                  context.pop();
                                },
                                child: Text('Cancel'),
                              ),
                              FButton(
                                onPress: _isLoading
                                    ? null
                                    : () async {
                                        if (_formKey.currentState!.validate()) {
                                          setState(() => _isLoading = true);
                                          ref
                                                  .read(
                                                    SharedResources
                                                        .threadActivityProvider
                                                        .notifier,
                                                  )
                                                  .state =
                                              true;
                                          try {
                                            final currentUser = await ref
                                                .read(
                                                  SharedResources
                                                      .profileRepositoryProvider,
                                                )
                                                .getCurrentProfile();
                                            final newProduct = Product(
                                              id: _productId,
                                              name: _nameController.text
                                                  .trim()
                                                  .toUpperCase(),
                                              companyId:
                                                  currentUser!.companyId!,
                                              skuBase: _skuBaseController.text
                                                  .trim()
                                                  .toUpperCase(),
                                              slug: _slugController.text
                                                  .trim()
                                                  .toLowerCase(),
                                              unitOfMeasurement:
                                                  _unitOfMeasurementController
                                                      .text
                                                      .trim()
                                                      .toUpperCase(),
                                              description:
                                                  _descriptionController.text
                                                      .trim(),
                                              categoryId:
                                                  _categoryController.value!.id,
                                              unitPrice: double.parse(
                                                _unitPriceController.text
                                                    .trim()
                                                    .replaceAll(',', ''),
                                              ),
                                              inputTaxRate:
                                                  ((double.parse(
                                                    _taxRateController.text
                                                        .trim(),
                                                  )) /
                                                  100),
                                              costPrice: double.parse(
                                                _costPriceController.text
                                                    .trim()
                                                    .replaceAll(',', ''),
                                              ),
                                              isActive: true,
                                              createdAt: DateTime.now(),
                                            );
                                            await ref
                                                .read(
                                                  SharedResources
                                                      .productRepositoryProvider,
                                                )
                                                .upsertProduct(newProduct);
                                            CacheInvalidationService.setUserActive(
                                              true,
                                            );
                                            ref.invalidate(
                                              SharedResources
                                                  .productsNotifierProvider,
                                            );
                                            if (context.mounted) {
                                              context.pop();
                                            }
                                          } catch (e) {
                                            if (context.mounted) {
                                              showFToast(
                                                context: context,
                                                title: Text('Insert Error'),
                                                description: Text(
                                                  'Error message: $e',
                                                ),
                                              );
                                            }
                                          } finally {
                                            CacheInvalidationService.setUserActive(
                                              false,
                                            );
                                            ref
                                                    .read(
                                                      SharedResources
                                                          .threadActivityProvider
                                                          .notifier,
                                                    )
                                                    .state =
                                                false;
                                            if (mounted)
                                              setState(
                                                () => _isLoading = false,
                                              );
                                          }
                                        }
                                      },
                                child: _isLoading
                                    ? SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : Text('Create'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
