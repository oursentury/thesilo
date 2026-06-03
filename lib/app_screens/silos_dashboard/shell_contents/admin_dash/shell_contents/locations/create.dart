import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/shared_notifiers.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';

class CreateLocation extends ConsumerStatefulWidget {
  const CreateLocation({super.key});

  @override
  ConsumerState<CreateLocation> createState() => _CreateLocationState();
}

class _CreateLocationState extends ConsumerState<CreateLocation> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _street = TextEditingController();
  final TextEditingController _city = TextEditingController();
  final TextEditingController _zipCode = TextEditingController();
  final TextEditingController _country = TextEditingController();
  final TextEditingController _state = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final FTimeFieldController _weekdaysOpen = FTimeFieldController(
    validator: (time) => time == null ? 'This Field is required' : null,
  );
  final FTimeFieldController _weekdaysClose = FTimeFieldController(
    validator: (time) => time == null ? 'This Field is required' : null,
  );
  final FTimeFieldController _weekendsOpen = FTimeFieldController(
    validator: (time) => time == null ? 'This Field is required' : null,
  );
  final FTimeFieldController _weekendsClose = FTimeFieldController(
    validator: (time) => time == null ? 'This Field is required' : null,
  );
  final FSelectController<UserProfile> _userSelectController =
      FSelectController<UserProfile>();
  final FSelectController<bool> _isActiveController = FSelectController<bool>(
    value: true,
  );
  final FSelectController<String> _locationTypeController =
      FSelectController<String>(value: 'Branch');
  final FSelectController<String> _dbaController = FSelectController<String>();

  final String _locationId = Uuid().v4();
  final choices = [true, false];
  final locationTypes = ['Branch', 'Warehouse'];
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _street.dispose();
    _city.dispose();
    _zipCode.dispose();
    _country.dispose();
    _state.dispose();
    _phone.dispose();
    _weekdaysOpen.dispose();
    _weekdaysClose.dispose();
    _weekendsOpen.dispose();
    _weekendsClose.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final employeesAsync = ref.watch(SharedResources.employeesNotifierProvider);
    final companySettingsAsync = ref.watch(
      SharedResources.companySettingsNotifierProvider,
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
                      child: const Text('Locations'),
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
                                  ),
                                  label: Text('Location Name'),
                                  hint: 'Location name',
                                  description: Text(
                                    'This data cannot be changed after creation',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Location name is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _street,
                                  ),
                                  label: Text('Street'),
                                  hint: 'e.g. 123 Main St',
                                  description: Text(
                                    'Address cannot be changed after creation and will be used for all generated invoices and receipts.',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Location street is required';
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
                                          controller: _city,
                                        ),
                                        label: Text('City'),
                                        hint: 'e.g Uyo',
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'City is required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    SizedBox(
                                      width: 195,
                                      child: FTextFormField(
                                        control: FTextFieldControl.managed(
                                          controller: _state,
                                        ),
                                        label: Text('State'),
                                        hint: 'e.g Akwa Ibom',
                                        validator: (value) {
                                          if (value == null || value.isEmpty) {
                                            return 'State is required';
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
                                    controller: _country,
                                  ),
                                  label: Text('Country'),
                                  hint: 'e.g Nigeria',
                                  description: Text(
                                    'This data cannot be changed after creation',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Country is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _zipCode,
                                  ),
                                  label: Text('Zipcode'),
                                  hint: 'e.g 123456',
                                  description: Text(
                                    'This data cannot be changed after creation',
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Zipcode is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FTextFormField(
                                  control: FTextFieldControl.managed(
                                    controller: _phone,
                                  ),
                                  label: Text('Phone'),
                                  hint: 'e.g +234909876534',
                                  description: Text('For contact purposes.'),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Phone is required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: Row(
                                  spacing: 10,
                                  children: [
                                    SizedBox(
                                      width: 195,
                                      child: FTimeField(
                                        hour24: true,
                                        label: Text('Weekdays Open'),
                                        control: FTimeFieldControl.managed(
                                          controller: _weekdaysOpen,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 195,
                                      child: FTimeField(
                                        hour24: true,
                                        label: Text('Weekdays Close'),
                                        control: FTimeFieldControl.managed(
                                          controller: _weekdaysClose,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: Row(
                                  spacing: 10,
                                  children: [
                                    SizedBox(
                                      width: 195,
                                      child: FTimeField(
                                        hour24: true,
                                        label: Text('Weekend Open'),
                                        control: FTimeFieldControl.managed(
                                          controller: _weekendsOpen,
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      width: 195,
                                      child: FTimeField(
                                        hour24: true,
                                        label: Text('Weekend Close'),
                                        control: FTimeFieldControl.managed(
                                          controller: _weekendsClose,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: FSelect<String>.rich(
                                  control: FSelectControl.managed(
                                    controller: _locationTypeController,
                                  ),
                                  label: Text('Location Type'),
                                  format: (s) => s,
                                  children: [
                                    for (final locationType in locationTypes)
                                      FSelectItem(
                                        title: Text(locationType.toString()),
                                        value: locationType,
                                      ),
                                  ],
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
                              SizedBox(
                                width: 400,
                                child: companySettingsAsync.when(
                                  loading: () => FCircularProgress(),
                                  error: (error, stack) =>
                                      Center(child: Text('Error: $error')),
                                  data: (settings) {
                                    if (settings == null)
                                      return const SizedBox.shrink();
                                    if (settings.dba == null ||
                                        settings.dba!.isEmpty) {
                                      return const SizedBox.shrink();
                                    }
                                    debugPrint(settings.dba.toString());
                                    return FSelect<String>.search(
                                      hint: 'Select an identiy',
                                      clearable: true,
                                      description: Text(
                                        'This user will be visible on all invoice relating to this location',
                                      ),
                                      label: Text('Doing Business As'),
                                      control: FSelectControl.managed(
                                        controller: _dbaController,
                                      ),
                                      items: {
                                        for (var identity in settings.dba!)
                                          identity: identity,
                                      },
                                    );
                                  },
                                ),
                              ),
                              SizedBox(
                                width: 400,
                                child: employeesAsync.when(
                                  loading: () => LockedThread(),
                                  error: (error, stack) =>
                                      Center(child: Text('Error: $error')),
                                  data: (users) {
                                    return FSelect<UserProfile>.search(
                                      hint: 'Select a user',
                                      clearable: true,
                                      description: Text(
                                        'This user will be responsible for handling all products for this location',
                                      ),
                                      label: Text('Assigned Manager'),
                                      control: FSelectControl.managed(
                                        controller: _userSelectController,
                                      ),
                                      items: {
                                        for (var user in users)
                                          user.fullName ?? user.email: user,
                                      },
                                      onSaved: (value) {},
                                      validator: (value) {
                                        if (value != null &&
                                                value.role == 'ADMIN' ||
                                            value != null &&
                                                value.role == 'SUPER_ADMIN') {
                                          return 'This user is either an Admin or Super Admin and cannot be assigned to a location';
                                        }
                                        if (value != null &&
                                            value.role == 'CLERK') {
                                          return 'This operator has already been assigned to a location. Please reassign a new clerk to that location to free up this operator';
                                        }
                                        return null;
                                      },
                                      autovalidateMode: AutovalidateMode.always,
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
                                            if (!mounted) return;
                                            final locationAddress = {
                                              'street': _street.text,
                                              'city': _city.text,
                                              'state': _state.text,
                                              'country': _country.text,
                                              'zip': _zipCode.text,
                                              'phone': _phone.text,
                                            };
                                            final hoursOfOperation = {
                                              'weekdays':
                                                  '${_weekdaysOpen.value} - ${_weekdaysClose.value}',
                                              'weekends':
                                                  '${_weekendsOpen.value} - ${_weekendsClose.value}',
                                            };
                                            final currentUser = await ref
                                                .read(
                                                  SharedResources
                                                      .profileRepositoryProvider,
                                                )
                                                .getCurrentProfile();
                                            final newLocation = Location(
                                              id: _locationId,
                                              address: locationAddress,
                                              companyId:
                                                  currentUser!.companyId!,
                                              name: _nameController.text
                                                  .toUpperCase(),
                                              isActive:
                                                  _isActiveController.value ??
                                                  true,
                                              managerId: _userSelectController
                                                  .value
                                                  ?.id,
                                              locationType:
                                                  _locationTypeController
                                                      .value ??
                                                  'Branch',
                                              hoursOfOperation:
                                                  hoursOfOperation,
                                              dba:
                                                  _dbaController.value ??
                                                  SharedResources
                                                      .managerCompany!
                                                      .name,
                                              createdAt: DateTime.now(),
                                            );
                                            await ref
                                                .read(
                                                  SharedResources
                                                      .locationRepositoryProvider,
                                                )
                                                .createLocation(newLocation);
                                            CacheInvalidationService.setUserActive(
                                              true,
                                            );
                                            ref.invalidate(
                                              SharedResources
                                                  .locationsNotifierProvider,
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
