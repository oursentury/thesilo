import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/data_services/company_settings/company_setting_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class CompanySettings extends ConsumerStatefulWidget {
  const CompanySettings({super.key});

  @override
  ConsumerState<CompanySettings> createState() => _CompanySettingsState();
}

class _CompanySettingsState extends ConsumerState<CompanySettings>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // Controllers for editable fields
  final _dbaController = TextEditingController();
  final _invoiceNoteController = TextEditingController();
  final _taxRateController = TextEditingController();

  final FSelectController<TaxReturnFrequency> _taxReturnFrequencyController =
      FSelectController();
  final FSelectController<AccountingMethod> _accountingMethodController =
      FSelectController();
  final FSelectController<InventoryManagementMethod>
  _inventoryMethodController = FSelectController();

  CompanySetting? _previousCompanySettings;
  CompanySetting? _currentCompanySettings;

  @override
  void dispose() {
    _dbaController.dispose();
    _invoiceNoteController.dispose();
    _taxRateController.dispose();
    super.dispose();
  }

  /// Updates the text and select controllers based on the current local state
  void _updateControllers() {
    if (_currentCompanySettings == null) return;

    _dbaController.text = _currentCompanySettings!.dba?.join(', ') ?? '';
    _invoiceNoteController.text = _currentCompanySettings!.invoiceNote;
    _taxRateController.text = (_currentCompanySettings!.taxRate * 100)
        .toStringAsFixed(2);

    _taxReturnFrequencyController.value = TaxReturnFrequency.values.firstWhere(
      (e) => e.value == _currentCompanySettings!.taxReturnsFrequency,
      orElse: () => TaxReturnFrequency.annual,
    );
    _accountingMethodController.value = AccountingMethod.values.firstWhere(
      (e) => e.value == _currentCompanySettings!.accountingMethod,
      orElse: () => AccountingMethod.cash,
    );
    _inventoryMethodController.value = InventoryManagementMethod.values
        .firstWhere(
          (e) => e.value == _currentCompanySettings!.inventoryMethod,
          orElse: () => InventoryManagementMethod.fifo,
        );
  }

  @override
  Widget build(BuildContext context) {
    // 1. WATCH the provider here. This ensures the widget rebuilds when data arrives.
    final settingsAsync = ref.watch(
      SharedResources.companySettingsNotifierProvider,
    );

    // 2. Use .when to handle the state immediately
    return settingsAsync.when(
        loading: () => const LockedThread(),
        error: (err, stack) => Center(child: Text('Error: $err')),
        data: (settings) {
          // 3. This is where your debugPrint should go
          // If the DB actually has no settings for this company yet
          if (settings == null) {
            return const Center(
              child: Text("No settings found for this company."),
            );
          }

          // Sync local state with provider data ONLY if we haven't started editing yet
          if (_currentCompanySettings == null) {
            _previousCompanySettings = settings;
            _currentCompanySettings = settings;

            // We call this in a post-frame callback just to ensure controllers are ready
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _updateControllers(),
            );
          }

          // Use the local state to drive the UI
          final displaySettings = _currentCompanySettings!;
          final company = SharedResources.managerCompany!;
          final hasChanges = displaySettings != _previousCompanySettings;

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            color: context.theme.colors.background,
            alignment: Alignment.center,
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  // Header Row
                  Row(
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
                            child: Text(company.name, style: context.theme.typography.sm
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
                      if (hasChanges)
                        FButton(
                          variant: FButtonVariant.outline,
                          onPress: () {
                            setState(() {
                              _currentCompanySettings =
                                  _previousCompanySettings;
                              _updateControllers();
                            });
                          },
                          child: const Text('Revert Changes'),
                        ),
                      FButton(
                        variant: hasChanges
                            ? FButtonVariant.fuchsia
                            : FButtonVariant.ghost,
                        onPress: hasChanges
                            ? () async {
                                try {
                                  if (!_formKey.currentState!.validate()) {
                                    return;
                                  }
                                  await ref
                                      .read(
                                        SharedResources
                                            .settingsRepositoryProvider,
                                      )
                                      .updateSettings(_currentCompanySettings!);

                                  // Refresh the provider and reset state
                                  ref.invalidate(
                                    SharedResources
                                        .companySettingsNotifierProvider,
                                  );
                                  setState(() {
                                    _previousCompanySettings =
                                        _currentCompanySettings;
                                  });

                                  if (context.mounted) {
                                    showFToast(
                                      context: context,
                                      title: const Text(
                                        'Settings Updated Successfully',
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    showFToast(
                                      context: context,
                                      title: const Text('Update Error'),
                                      description: Text('Error: $e'),
                                    );
                                  }
                                }
                              }
                            : null,
                        child: Text(
                          'Save Changes',
                          style: TextStyle(
                            color: hasChanges
                                ? context.theme.colors.primaryForeground
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  // Body
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionHeader(
                            context: context,
                            title: 'General Settings',
                          ),
                          const SizedBox(height: 10),
                          _constrainedField(
                            FTextFormField(
                              control: FTextFieldControl.managed(
                                initial: TextEditingValue(text: company.name),
                              ),
                              label: const Text('Company Name:'),
                              enabled: false,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FTextFormField.multiline(
                              control: FTextFieldControl.managed(
                                initial: TextEditingValue(
                                  text:
                                      '${company.address['building_number'] ?? ''} ${company.address['address_line'] ?? ''}, Zip: ${company.address['zip_code'] ?? ''}',
                                ),
                              ),
                              enabled: false,
                              label: const Text('Company Address:'),
                              description: const Text(
                                'Edit by contacting support.',
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FTextFormField.multiline(
                              control: FTextFieldControl.managed(
                                controller: _dbaController,
                                onChange: (value) {
                                  setState(() {
                                    _currentCompanySettings =
                                        _currentCompanySettings?.copyWith(
                                          dba: value.text
                                              .split(',')
                                              .map((e) => e.trim())
                                              .toList(),
                                        );
                                  });
                                },
                              ),
                              label: const Text('Doing Business As:'),
                              hint:
                                  'e.g Haier Thermocool, HPZ Limited, PZ Cussons',
                              description: const Text(
                                'Trade names separated by commas.',
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FTextFormField.multiline(
                              control: FTextFieldControl.managed(
                                controller: _invoiceNoteController,
                                onChange: (value) {
                                  setState(() {
                                    _currentCompanySettings =
                                        _currentCompanySettings?.copyWith(
                                          invoiceNote: value.text,
                                        );
                                  });
                                },
                              ),
                              label: const Text('Invoice Note:'),
                              hint:
                                  'e.g. All items sold are subject to a 24h return policy',
                              description: const Text(
                                'Note appearing on every generated invoice.',
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),
                          _sectionHeader(
                            context: context,
                            title: 'Financials & Accounting',
                          ),
                          const SizedBox(height: 10),
                          _constrainedField(
                            FTextFormField(
                              control: FTextFieldControl.managed(
                                controller: _taxRateController,
                                onChange: (value) {
                                  final rate =
                                      double.tryParse(value.text) ?? 0.0;
                                  setState(() {
                                    _currentCompanySettings =
                                        _currentCompanySettings?.copyWith(
                                          taxRate: rate / 100,
                                        );
                                  });
                                },
                              ),
                              validator: (value) {
                                if (value == null) {
                                  return 'This field cannot be empty. If there is no tax rate, set to 0.0';
                                }
                                return null;
                              },
                              label: const Text('Tax Rate (%):'),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FSelect<TaxReturnFrequency>(
                              label: const Text('Tax Returns Frequency:'),
                              items: {
                                'ANNUAL': TaxReturnFrequency.annual,
                                'QUARTERLY': TaxReturnFrequency.quarterly,
                                'MONTHLY': TaxReturnFrequency.monthly,
                              },
                              control: FSelectControl.managed(
                                controller: _taxReturnFrequencyController,
                                onChange: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _currentCompanySettings =
                                        _currentCompanySettings?.copyWith(
                                          taxReturnsFrequency: value.value,
                                        );
                                  });
                                },
                              ),
                              validator: (value) {
                                if (value == null) {
                                  return 'This field cannot be empty';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FSelect<AccountingMethod>(
                              label: const Text('Accounting Method:'),
                              items: {
                                'CASH': AccountingMethod.cash,
                                'ACCRUAL': AccountingMethod.accrual,
                              },
                              control: FSelectControl.managed(
                                controller: _accountingMethodController,
                                onChange: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _currentCompanySettings =
                                        _currentCompanySettings?.copyWith(
                                          accountingMethod: value.value,
                                        );
                                  });
                                },
                              ),
                              validator: (value) {
                                if (value == null) {
                                  return 'This field cannot be empty';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FSelect<InventoryManagementMethod>(
                              label: const Text('Inventory Management Method:'),
                              items: {
                                'FIFO': InventoryManagementMethod.fifo,
                                'LIFO': InventoryManagementMethod.lifo,
                                'AVERAGE': InventoryManagementMethod.average,
                              },
                              control: FSelectControl.managed(
                                controller: _inventoryMethodController,
                                onChange: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _currentCompanySettings =
                                        _currentCompanySettings?.copyWith(
                                          inventoryMethod: value.value,
                                        );
                                  });
                                },
                              ),
                              validator: (value) {
                                if (value == null) {
                                  return 'This field cannot be empty';
                                }
                                return null;
                              },
                            ),
                          ),

                          const SizedBox(height: 40),
                          _sectionHeader(
                            context: context,
                            title: 'DANGER ZONE',
                            isDanger: true,
                          ),
                          const SizedBox(height: 10),
                          _constrainedField(
                            TextButton(
                              style: ButtonStyle(
                                backgroundColor: WidgetStateProperty.all<Color>(
                                  context.theme.colors.destructive,
                                ),
                              ),
                              onPressed: () {},
                              child: Text(
                                'DELETE COMPANY',
                                style: TextStyle(
                                  color: context
                                      .theme
                                      .colors
                                      .destructiveForeground,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 50,
                          ), // Bottom padding for scroll
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
    );
  }

  Widget _sectionHeader({
    required BuildContext context,
    required String title,
    bool isDanger = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: context.theme.typography.sm.copyWith(
            color: !isDanger
                ? context.theme.extension<Accent>().color.withValues(alpha: 0.7)
                : context.theme.colors.error,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 400, child: FDivider()),
      ],
    );
  }

  Widget _constrainedField(Widget child) {
    return SizedBox(width: 400, child: child);
  }
}
