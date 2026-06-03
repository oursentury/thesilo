import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/data_services/suppliers/supplier_model.dart';
import 'package:thesilo/shared_notifiers.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

class CreateSupplier extends ConsumerStatefulWidget {
  const CreateSupplier({super.key});

  @override
  ConsumerState<CreateSupplier> createState() => _CreateSupplierState();
}

class _CreateSupplierState extends ConsumerState<CreateSupplier> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  //final FSelectController<bool> _categoryController =
  //    FSelectController(value: true);
  final String _supplierId = Uuid().v4();
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _contactNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                      child: const Text('Suppliers'),
                    ),
                    FBreadcrumbItem(
                      current: true,
                      onPress: null,
                      child: Text(
                        'Add Supplier',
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
                                  ),
                                  label: Text('Supplier Name'),
                                  hint: 'e.g. PZ Limited',
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Supplier name is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _contactNameController,
                                  ),
                                  label: Text('Contact Name'),
                                  hint: 'e.g. John Doe',
                                  description: Text(
                                    'Name of supplier\'s contact person.',
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _emailController,
                                  ),
                                  label: Text('Supplier Email'),
                                  hint: 'e.g. pz.cussons@example.com',
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return null;
                                    }
                                    if (EmailValidator.validate(value, true)) {
                                      return null;
                                    }

                                    return 'Invalid email address';
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _phoneController,
                                  ),
                                  label: Text('Phone Number'),
                                  hint: 'e.g. 1234567890',
                                  description: Text(
                                    'The phone number defines the contact information for the supplier.',
                                  ),
                                  validator: (value) {
                                    if (phoneValidator(value) == null) {
                                      return null;
                                    }
                                    return phoneValidator(value);
                                  },
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _addressController,
                                  ),
                                  label: Text('Address'),
                                  hint: 'e.g. 123 Main St',
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return null;
                                    }
                                    return null;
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
                                            final newSupplier = Supplier(
                                              companyId: currentUser!.companyId,
                                              id: _supplierId,
                                              name: _nameController.text.trim(),
                                              address: _addressController.text
                                                  .trim(),
                                              category: 'General',
                                              contactName:
                                                  _contactNameController.text
                                                      .trim(),
                                              email: _emailController.text
                                                  .trim(),
                                              phone: _phoneController.text
                                                  .trim(),
                                            );
                                            await ref
                                                .read(
                                                  SharedResources
                                                      .supplierRepositoryProvider,
                                                )
                                                .saveSupplier(newSupplier);
                                            CacheInvalidationService.setUserActive(
                                              true,
                                            );
                                            ref.invalidate(
                                              SharedResources
                                                  .suppliersNotifierProvider,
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
                                    : Text('Add'),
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

String? phoneValidator(String? value) {
  if (value == null || value.isEmpty) {
    return null; // or return 'Phone number is required' if you want
  }

  // Very loose: at least 7–15 digits, allow +, spaces, parens, dashes, dots
  final relaxedPattern = r'^[+]?[\d\s\-\(\)\.]+$';
  final digits = value.replaceAll(RegExp(r'\D'), '');

  if (!RegExp(relaxedPattern).hasMatch(value)) {
    return 'Invalid phone number format';
  }
  if (digits.length < 7 || digits.length > 15) {
    return 'Phone number must have 7–15 digits';
  }

  return null;
}
