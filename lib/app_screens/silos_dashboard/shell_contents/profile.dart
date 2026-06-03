import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/data_services/user_settings/user_setting_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class ProfileManagement extends ConsumerStatefulWidget {
  const ProfileManagement({super.key});

  @override
  ConsumerState<ProfileManagement> createState() => _ProfileManagementState();
}

class _ProfileManagementState extends ConsumerState<ProfileManagement>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();

  // Controllers for editable fields
  final _lowStockThresholdController = TextEditingController();
  final FSelectController<bool> _autoPrintRecieptsController = FSelectController();
  final FSelectController<TableDensity> _tableDensityController = FSelectController();

  final FSelectController<ThemeSetting> _themeController =
      FSelectController();
  final FSelectController<PrinterType> _printerTypeController =
      FSelectController();

  UserSettings? _previousUserSettings;
  UserSettings? _currentUserSettings;

  @override
  void dispose() {
    _lowStockThresholdController.dispose();
    _autoPrintRecieptsController.dispose();
    _tableDensityController.dispose();
    _themeController.dispose();
    _printerTypeController.dispose();
    super.dispose();
  }

  /// Updates the text and select controllers based on the current local state
  void _updateControllers() {
    if (_currentUserSettings == null) return;

    _lowStockThresholdController.text = _currentUserSettings!.lowStockThreshold.toString();
    _autoPrintRecieptsController.value = _currentUserSettings!.autoPrintReceipts;

    _themeController.value = ThemeSetting.values.firstWhere(
      (e) => e.value == _currentUserSettings!.themeMode,
      orElse: () => ThemeSetting.system,
    );
    _printerTypeController.value = PrinterType.values.firstWhere(
      (e) => e.value == _currentUserSettings!.printerType,
      orElse: () => PrinterType.a4,
    );
    _tableDensityController.value = TableDensity.values.firstWhere(
      (e) => e.value == _currentUserSettings!.tableDensity,
      orElse: () => TableDensity.compact,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. WATCH the provider here. This ensures the widget rebuilds when data arrives.
    final settingsAsync = ref.watch(
      SharedResources.userSettingsNotifierProvider,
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
              child: Text("No settings found for this user."),
            );
          }

          // Sync local state with provider data ONLY if we haven't started editing yet
          if (_currentUserSettings == null) {
            _previousUserSettings = settings;
            _currentUserSettings = settings;

            // We call this in a post-frame callback just to ensure controllers are ready
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _updateControllers(),
            );
          }

          // Use the local state to drive the UI
          final displaySettings = _currentUserSettings!;
          final user = SharedResources.managerProfile!;
          if (_currentUserSettings != null && _previousUserSettings != null) {
            debugPrint('LowStock: ${_currentUserSettings!.lowStockThreshold == _previousUserSettings!.lowStockThreshold}');
            debugPrint('AutoPrint: ${_currentUserSettings!.autoPrintReceipts == _previousUserSettings!.autoPrintReceipts}');
            debugPrint('Theme: ${_currentUserSettings!.themeMode == _previousUserSettings!.themeMode}');
            debugPrint('Density: ${_currentUserSettings!.tableDensity == _previousUserSettings!.tableDensity}');
          }
          final hasChanges = displaySettings != _previousUserSettings;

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
                            child: Text(user.fullName!, style: context.theme.typography.sm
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
                              _currentUserSettings =
                                  _previousUserSettings;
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
                                            .profileSettingsRepositoryProvider,
                                      )
                                      .saveSettings(_currentUserSettings!);

                                  // Refresh the provider and reset state
                                  ref.invalidate(
                                    SharedResources
                                        .userSettingsNotifierProvider,
                                  );
                                  setState(() {
                                    _previousUserSettings =
                                        _currentUserSettings;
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
                                initial: TextEditingValue(text: user.fullName!),
                              ),
                              label: const Text('Full Name:'),
                              description: Text('Edit by contacting support'),
                              enabled: false,
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FTextFormField(
                              control: FTextFieldControl.managed(
                                initial: TextEditingValue(
                                  text: SharedResources.managerCompany!.name),
                              ),
                              enabled: false,
                              label: const Text('Company Name:'),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FTextFormField(
                              control: FTextFieldControl.managed(
                                controller: _lowStockThresholdController,
                                onChange: (value) {
                                  setState(() {
                                    _currentUserSettings =
                                        _currentUserSettings?.copyWith(
                                          lowStockThreshold: double.tryParse(value.text) ?? 0.0,
                                        );
                                  });
                                },
                              ),
                              label: const Text('Low Stock Threshold:'),
                              hint: 'e.g 10.00',
                              description: const Text(
                                'Enter the general threshold for low stock items.',
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FSelect<bool>(
                              control: FSelectControl.managed(
                                controller: _autoPrintRecieptsController,
                                onChange: (value) {
                                  setState(() {
                                    _currentUserSettings =
                                        _currentUserSettings?.copyWith(
                                          autoPrintReceipts: value,
                                        );
                                  });
                                },
                              ),
                              items: {
                                "Yes" : true,
                                "No" : false
                              },
                              label: const Text('Auto Print Receipts:'),
                              description: const Text(
                                'Should receipts be automatically printed?',
                              ),
                            ),
                          ),

                          const SizedBox(height: 40),
                          _sectionHeader(
                            context: context,
                            title: 'App Settings',
                          ),
                          const SizedBox(height: 10),
                          _constrainedField(
                            FSelect<TableDensity>(
                              control: FSelectControl.managed(
                                controller: _tableDensityController,
                                onChange: (value) {
                                  if(value == null) return;
                                  setState(() {
                                    _currentUserSettings =
                                        _currentUserSettings?.copyWith(
                                          tableDensity: value.label,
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
                              label: const Text('Table Density:'),
                              items: {
                                'COMPACT': TableDensity.compact,
                                'SPACIOUS': TableDensity.spacious,
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          _constrainedField(
                            FSelect<ThemeSetting>(
                              label: const Text('Theme:'),
                              items: {
                                'SYSTEM': ThemeSetting.system,
                                'LIGHT': ThemeSetting.light,
                                'DARK': ThemeSetting.dark,
                              },
                              control: FSelectControl.managed(
                                controller: _themeController,
                                onChange: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _currentUserSettings =
                                        _currentUserSettings?.copyWith(
                                          themeMode: value.value,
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
                            FSelect<PrinterType>(
                              label: const Text('Printer Type:'),
                              items: {
                                'A4': PrinterType.a4,
                                'Thermal 80mm': PrinterType.thermal_80mm,
                                'Thermal 58mm': PrinterType.thermal_58mm,
                              },
                              control: FSelectControl.managed(
                                controller: _printerTypeController,
                                onChange: (value) {
                                  if (value == null) return;
                                  setState(() {
                                    _currentUserSettings =
                                        _currentUserSettings?.copyWith(
                                          printerType: value.value,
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
                                'DELETE ACCOUNT',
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
