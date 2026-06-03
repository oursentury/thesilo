import 'package:email_validator/email_validator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/data_services/companies/company_model.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:uuid/uuid.dart';

class CompanyProfiling extends ConsumerStatefulWidget {
  final String userProfileId;
  const CompanyProfiling({super.key, required this.userProfileId});

  @override
  ConsumerState<CompanyProfiling> createState() => _CompanyProfilingState();
}

class _CompanyProfilingState extends ConsumerState<CompanyProfiling> {
  final _key = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _slugController = TextEditingController();
  final TextEditingController _buildingNumber = TextEditingController();
  final TextEditingController _addressLine = TextEditingController();
  final TextEditingController _zipCode = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _businessEmailController =
      TextEditingController();

  Map<String, String>? _companyAddress;
  Company company = Company.empty();
  final companyId = Uuid().v4();

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _slugController.dispose();
    _buildingNumber.dispose();
    _addressLine.dispose();
    _zipCode.dispose();
    _descriptionController.dispose();
    _businessEmailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _key,
    child: Container(
      alignment: Alignment.center,
      color: context.theme.colors.background,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 30,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SvgPicture.asset(
              'assets/thesilo_logo.svg',
              height: 24,
              width: 106,
            ),
          ),
          Column(
            spacing: 10,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 300,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _nameController,
                  ),
                  label: null,
                  hint: 'Company name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your company name';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 300,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _businessEmailController,
                  ),
                  label: null,
                  hint: 'Company email',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your business email';
                    }
                    if (!EmailValidator.validate(value)) {
                      return 'Please enter a valid business email';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 300,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _slugController,
                  ),
                  label: null,
                  description: Text(
                    'This is a website friendly identifier for your company.',
                  ),
                  hint: 'Slug e.g. acme-corp',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your slug';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 300,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _buildingNumber,
                  ),
                  label: null,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  hint: 'Building number',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your building number';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 300,
                child: FTextFormField(
                  control: FTextFieldControl.managed(controller: _zipCode),
                  label: null,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  hint: 'Headquarter zip code',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your zip code';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 300,
                child: FTextFormField(
                  control: FTextFieldControl.managed(controller: _addressLine),
                  label: null,
                  hint: 'Headquarter Address',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your headquarter address';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(
                width: 300,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _codeController,
                  ),
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  suffixBuilder: (context, style, states) => FButton.icon(
                    child: Icon(
                      FIcons.iterationCw,
                      color: context.theme.colors.primary,
                    ),
                    onPress: () {
                      // Implement the logic to generate a new company code
                      setState(() {
                        _codeController.text =
                            Miscellaneous.generateCompanyCode();
                      });
                    },
                  ),
                  label: null,
                  description: Text(
                    'This code will be used by your employees to join your company.',
                  ),
                  hint: 'company code',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'please enter the company code for your company';
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(height: 20),
              SizedBox(
                width: 300,
                child: Row(
                  spacing: 10,
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    FButton.icon(
                      child: Icon(
                        FIcons.arrowLeft,
                        size: 16,
                        color: context.theme.colors.primary,
                      ),
                      onPress: () {
                        context.pop();
                      },
                    ),
                    FButton.icon(
                      variant: .fuchsia,
                      child: Icon(
                        FIcons.check,
                        size: 16,
                        color: context.theme.colors.primaryForeground,
                      ),
                      onPress: () async {
                        if (_key.currentState!.validate()) {
                          final companyId = Uuid().v4();
                          ref
                                  .read(
                                    SharedResources
                                        .threadActivityProvider
                                        .notifier,
                                  )
                                  .state =
                              true;
                          try {
                            _companyAddress = {
                              'building_number': _buildingNumber.text,
                              'address_line': _addressLine.text,
                              'zip_code': _zipCode.text,
                            };
                            debugPrint(widget.userProfileId);
                            company = company.copyWith(
                              id: companyId,
                              name: _nameController.text,
                              ownerId: widget.userProfileId,
                              address: _companyAddress,
                              businessEmail: _businessEmailController.text,
                              description: _descriptionController.text,
                              slug: _slugController.text,
                              companyCode: _codeController.text,
                              //logoUrl: _logoUrlController.text,
                              createdAt: DateTime.now(),
                              subscriptionPlan: SubscriptionPlan.free.value,
                            );
                            await ref
                                .read(SharedResources.companyRepositoyProvider)
                                .createCompany(company);

                            await Miscellaneous.refreshSession();

                            if (context.mounted) {
                              context.go('/admin/locations');
                            }
                          } catch (e) {
                            if (context.mounted) {
                              showFToast(
                                context: context,
                                title: Text('Company Registration Failed'),
                                description: Text('Error message: $e'),
                              );
                            }
                            debugPrint(
                              'Error occurred during Company Registration: $e',
                            );
                          } finally {
                            ref
                                    .read(
                                      SharedResources
                                          .threadActivityProvider
                                          .notifier,
                                    )
                                    .state =
                                false;
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
