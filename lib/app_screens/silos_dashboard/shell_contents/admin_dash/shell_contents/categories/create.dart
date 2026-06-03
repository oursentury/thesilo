import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/data_services/categories/category_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/shared_notifiers.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

class CreateCategory extends ConsumerStatefulWidget {
  const CreateCategory({super.key});

  @override
  ConsumerState<CreateCategory> createState() => _CreateCategoryState();
}

class _CreateCategoryState extends ConsumerState<CreateCategory> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final FSelectController<ProductCategory> _parentCategoryController =
      FSelectController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _slugController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _sortOrderController = TextEditingController();
  final FSelectController<bool> _isActiveController = FSelectController(
    value: true,
  );
  final String _categoryId = Uuid().v4();
  final choices = [true, false];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _parentCategoryController.addListener(() {
      _sortOrderController.value = TextEditingValue(
        text: _parentCategoryController.value == null
            ? '10000'
            : _parentCategoryController.value!.sortOrder.toString(),
      );
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _descriptionController.dispose();
    _sortOrderController.dispose();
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
                      child: const Text('Categories'),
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
                                child: categoriesAsync.when(
                                  loading: () => LockedThread(),
                                  error: (error, stack) =>
                                      Center(child: Text('Error: $error')),
                                  data: (categories) =>
                                      FSelect<ProductCategory>.search(
                                        control: FSelectControl.managed(
                                          controller: _parentCategoryController,
                                        ),
                                        label: Text('Parent Category'),
                                        description: Text(
                                          'This is the parent category for the new category. e.g. "Electronics" supercedes "Gadgets". Can be left blank if no parent category is required.',
                                        ),
                                        filter: (query) => categories.where(
                                          (e) => e.name.toLowerCase().contains(
                                            query.toLowerCase(),
                                          ),
                                        ),
                                        items: {
                                          for (final category in categories)
                                            category.name: category,
                                        },
                                      ),
                                ),
                              ),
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
                                  label: Text('Category Name'),
                                  hint: 'e.g. Electronics',
                                  description: Text(
                                    'This data cannot be changed after creation',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Category name is required';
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
                                    onChange: (value) {
                                      _slugController.text = _slugController
                                          .text
                                          .trim();
                                      _slugController.text = createSlug(
                                        _slugController.text,
                                      );
                                    },
                                  ),
                                  label: Text('Slug [Generated]'),
                                  hint: 'e.g. electronics',
                                  description: Text(
                                    'Web friendly identifier for the category. Is unique, Automatically generated from category name, and cannot be changed after creation.',
                                  ),
                                  enabled: false,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Category slug is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _descriptionController,
                                  ),
                                  label: Text('Description'),
                                  hint:
                                      'e.g. Encompasses all electronic appliances',
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _sortOrderController,
                                  ),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  label: Text('Sort Order'),
                                  hint: 'e.g. 10000',
                                  description: Text(
                                    'The sort order defines the specific sequence (ascending or descending) in which data is arranged during query execution. This can be used to control the display order of categories.',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Sort Order is required';
                                    }
                                    if (int.tryParse(value) == null) {
                                      return 'Sort Order must be a number';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FSelect<bool>.rich(
                                  control: FSelectControl.managed(
                                    controller: _isActiveController,
                                  ),
                                  label: Text('Is Active?'),
                                  format: (s) => s.toString().toUpperCase(),
                                  children: [
                                    for (final choice in choices)
                                      FSelectItem(
                                        title: Text(
                                          choice.toString().toUpperCase(),
                                        ),
                                        value: choice,
                                      ),
                                  ],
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
                                            final newProductCategory =
                                                ProductCategory(
                                                  id: _categoryId,
                                                  parentId:
                                                      _parentCategoryController
                                                          .value
                                                          ?.id,
                                                  name: _nameController.text
                                                      .trim()
                                                      .toUpperCase(),
                                                  companyId:
                                                      currentUser!.companyId!,
                                                  sortOrder:
                                                      int.tryParse(
                                                        _sortOrderController
                                                            .text
                                                            .trim(),
                                                      ) ??
                                                      1,
                                                  slug: _slugController.text
                                                      .trim(),
                                                  isActive:
                                                      _isActiveController
                                                          .value ??
                                                      true,
                                                  description:
                                                      _descriptionController
                                                          .text
                                                          .trim(),
                                                  createdAt: DateTime.now(),
                                                );
                                            await ref
                                                .read(
                                                  SharedResources
                                                      .categoryRepositoryProvider,
                                                )
                                                .createCategory(
                                                  newProductCategory,
                                                );
                                            CacheInvalidationService.setUserActive(
                                              true,
                                            );
                                            ref.invalidate(
                                              SharedResources
                                                  .productCategoryNotifierProvider,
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
                                    ? const SizedBox(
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

String createSlug(String name) {
  if (name.trim().isEmpty) return 'untitled';

  // 1. Convert to lowercase and normalize
  String slug = _normalizeDiacritics(name.toLowerCase());

  // 2. Map of symbols to words
  final Map<String, String> symbolMap = {
    '&': '-and-',
    '+': '-plus-',
    '/': '-slash-',
    '\\': '-backslash-',
    '.': '-dot-',
    '@': '-at-',
    '#': '-sharp-', // or 'hash'
    '%': '-percent-',
    '=': '-equals-',
    '\$': '-dollar-',
    '€': '-euro-',
    '£': '-pound-',
    '*': '-star-',
    '<': '-less-than-',
    '>': '-greater-than-',
  };

  // Replace each symbol from the map
  symbolMap.forEach((symbol, replacement) {
    slug = slug.replaceAll(symbol, replacement);
  });

  // 3. Clean up all other non-alphanumeric characters with a dash
  // (e.g., emojis, parentheses, quotes, or brackets)
  slug = slug.replaceAll(RegExp(r'[^a-z0-9]'), '-');

  // 4. Final cleaning: replace multiple dashes and trim ends
  slug = slug.replaceAll(RegExp(r'-+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');

  return slug.isEmpty ? 'untitled' : slug;
}

String _normalizeDiacritics(String text) {
  // Map of accented characters to their base versions
  const Map<String, String> diacritics = {
    'à': 'a',
    'á': 'a',
    'â': 'a',
    'ã': 'a',
    'ä': 'a',
    'å': 'a',
    'ā': 'a',
    'ă': 'a',
    'ą': 'a',
    'è': 'e',
    'é': 'e',
    'ê': 'e',
    'ë': 'e',
    'ē': 'e',
    'ĕ': 'e',
    'ė': 'e',
    'ę': 'e',
    'ì': 'i',
    'í': 'i',
    'î': 'i',
    'ï': 'i',
    'ī': 'i',
    'ĩ': 'i',
    'ĭ': 'i',
    'ò': 'o',
    'ó': 'o',
    'ô': 'o',
    'õ': 'o',
    'ö': 'o',
    'ø': 'o',
    'ō': 'o',
    'ŏ': 'o',
    'ő': 'o',
    'ù': 'u',
    'ú': 'u',
    'û': 'u',
    'ü': 'u',
    'ũ': 'u',
    'ū': 'u',
    'ŭ': 'u',
    'ů': 'u',
    'ű': 'u',
    'ų': 'u',
    'ý': 'y',
    'ÿ': 'y',
    'ŷ': 'y',
    'ç': 'c',
    'ć': 'c',
    'ĉ': 'c',
    'ċ': 'c',
    'č': 'c',
    'ñ': 'n',
    'ń': 'n',
    'ņ': 'n',
    'ň': 'n',
    'ß': 'ss',
    'ś': 's',
    'ŝ': 's',
    'ş': 's',
    'š': 's',
  };

  String output = text;
  diacritics.forEach((key, value) {
    output = output.replaceAll(key, value);
  });

  return output;
}
