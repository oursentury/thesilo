import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/data_services/customers/customer_model.dart';
import 'package:thesilo/shared_notifiers.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:uuid/uuid.dart';

class AddCustomerSheet extends ConsumerStatefulWidget {
  final FLayout side;

  const AddCustomerSheet({super.key, required this.side});

  @override
  ConsumerState<AddCustomerSheet> createState() => _AddCustomersSheetState();
}

class _AddCustomersSheetState extends ConsumerState<AddCustomerSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerPhoneController =
      TextEditingController();
  final TextEditingController _customerEmailController =
      TextEditingController();
  final TextEditingController _customerAddressController =
      TextEditingController();
  final FSelectController<CustomerType> _customerTypeController =
      FSelectController<CustomerType>();
  final _customerId = Uuid().v4();
  bool _isLoading = false;

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _customerEmailController.dispose();
    _customerAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Container(
        height: double.infinity,
        width: 800,
        decoration: BoxDecoration(
          color: context.theme.colors.background,
          border: widget.side == FLayout.rtl
              ? Border.symmetric(
                  horizontal: BorderSide(color: context.theme.colors.border),
                )
              : Border.symmetric(
                  vertical: BorderSide(color: context.theme.colors.border),
                ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 400,
                child: FSelect<CustomerType>(
                  control: FSelectControl.managed(
                    controller: _customerTypeController,
                  ),
                  label: Text("Customer Type"),
                  items: {
                    CustomerType.walkInCustomer.value:
                        CustomerType.walkInCustomer,
                    CustomerType.walkInCompany.value:
                        CustomerType.walkInCompany,
                    CustomerType.registeredCustomer.value:
                        CustomerType.registeredCustomer,
                    CustomerType.registeredCompany.value:
                        CustomerType.registeredCompany,
                  },
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _customerNameController,
                  ),
                  hint: 'e.g. John Doe',
                  label: Text("Customer Name"),
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _customerPhoneController,
                  ),
                  hint: "e.g. +234786088892",
                  validator: (value) {
                    if (value == null) {
                      return;
                    }
                    return null;
                  },
                  label: Text("Customer Phone"),
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _customerEmailController,
                  ),
                  hint: "e.g. customer@example.com",
                  validator: (value) {
                    if (value != null) {
                      EmailValidator.validate(value);
                    }
                    return;
                  },
                  label: Text("Customer Email"),
                ),
              ),
              SizedBox(
                width: 400,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _customerAddressController,
                  ),
                  hint: "e.g. 123 Main St, City, Country",
                  label: Text("Customer Address"),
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
                        Navigator.of(context).pop();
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

                                  // 1. Safe Check: Ensure user is logged in/available
                                  if (currentUser == null ||
                                      currentUser.companyId == null) {
                                    if (context.mounted) {
                                      showFToast(
                                        context: context,
                                        title: const Text('Error'),
                                        description: const Text(
                                          'User profile or Company ID not found.',
                                        ),
                                      );
                                    }
                                    return;
                                  }

                                  final newCustomer = Customer(
                                    id: _customerId,
                                    companyId: currentUser.companyId!,
                                    name: _customerNameController.text.trim(),
                                    customerType:
                                        _customerTypeController.value!.value,
                                    email:
                                        _customerEmailController.text
                                            .trim()
                                            .isNotEmpty
                                        ? _customerEmailController.text.trim()
                                        : null,
                                    phone:
                                        _customerPhoneController.text
                                            .trim()
                                            .isNotEmpty
                                        ? _customerPhoneController.text.trim()
                                        : null,
                                    address:
                                        _customerAddressController.text
                                            .trim()
                                            .isNotEmpty
                                        ? _customerAddressController.text.trim()
                                        : null,
                                    createdAt: DateTime.now(),
                                    totalSalesCount: 0,
                                    totalItemsBought: 0,
                                    totalValueSpent: 0.0,
                                    lastPurchaseDate: null,
                                  );
                                  await ref
                                      .read(
                                        SharedResources
                                            .customerRepositoryProvider,
                                      )
                                      .saveCustomer(newCustomer);
                                  CacheInvalidationService.setUserActive(true);
                                  ref.invalidate(
                                    SharedResources.customerNotifierProvider,
                                  );
                                  if (context.mounted) {
                                    Navigator.of(context).pop();
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    showFToast(
                                      context: context,
                                      title: Text('Insert Error'),
                                      description: Text('Error message: $e'),
                                    );
                                  }
                                } finally {
                                  CacheInvalidationService.setUserActive(false);
                                  ref
                                          .read(
                                            SharedResources
                                                .threadActivityProvider
                                                .notifier,
                                          )
                                          .state =
                                      false;
                                  if (mounted) {
                                    setState(() => _isLoading = false);
                                  }
                                }
                              }
                              return;
                            },
                      child: _isLoading
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text('Add'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
