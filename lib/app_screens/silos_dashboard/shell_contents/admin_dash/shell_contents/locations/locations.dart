import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/locations/location_model.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class Locations extends ConsumerStatefulWidget {
  const Locations({super.key});

  @override
  ConsumerState<Locations> createState() => _LocationsState();
}

class _LocationsState extends ConsumerState<Locations>
    with TickerProviderStateMixin {
  FPopoverController? _popoverController;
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
    final locationsAsync = ref.watch(SharedResources.locationsNotifierProvider);
    final employeesAsync = ref.watch(SharedResources.employeesNotifierProvider);
    final FSelectController<UserProfile> employeesController =
        FSelectController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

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
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  FBreadcrumb(
                    children: [
                      FBreadcrumbItem(onPress: null, child: const Text('The Silo')),
                  FBreadcrumbItem(
                    current: true,
                    onPress: null,
                    child: Text('Locations', style: context.theme.typography.sm
                        .copyWith(
                          color: context.theme
                              .extension<Accent>()
                              .color,
                          fontWeight: FontWeight.w500,
                        ),),
                  ),]),
              const SizedBox(),
              FButton.icon(
                onPress: () {
                  setState(() {
                    ref.invalidate(SharedResources.locationsNotifierProvider);
                  });
                },
                child: Icon(
                  FIcons.refreshCw,
                  color: context.theme.colors.primary,
                ),
              ),
              FButton.icon(
                onPress: () {
                  context.go('/admin/locations/create');
                },
                child: Icon(FIcons.plus, color: context.theme.colors.primary),
              ),
            ],
          ),)),
        Expanded(
          child: locationsAsync.when(
            loading: () => LockedThread(),
            error: (error, stack) => Center(child: Text('Error: $error')),
            data: (locations) {
              return employeesAsync.when(
                loading: () => LockedThread(),
                error: (error, stack) => Center(child: Text('Error: $error')),
                data: (employees) {
                  if (locations.isEmpty) {
                    debugPrint('$locations');
                    return const Center(child: Text('No locations found'));
                  }
                    return InteractiveDataTable<Location>(
                      items: locations,
                      actionsBuilder: (location) => FPopoverMenu(
                        control: FPopoverControl.managed(),
                        menu: [
                          FItemGroup(
                            children: [
                              FItem(
                                title: const Text('Assign Manager'),
                                onPress: () {
                                  _popoverController!.hide();
                                  showFDialog(
                                    useRootNavigator: true,
                                    context: context,
                                    builder: (context, style, animation) => FDialog(
                                      constraints: BoxConstraints(
                                        maxWidth: 400,
                                      ),
                                      animation: animation,
                                      direction: Axis.horizontal,
                                      actions: [
                                        FButton(
                                          variant: .outline,
                                          child: const Text('Cancel'),
                                          onPress: () {
                                            ref.invalidate(
                                              SharedResources
                                                  .employeesNotifierProvider,
                                            );
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                        FButton(
                                          child: const Text('Confirm'),
                                          onPress: () async {
                                            ref
                                                .read(
                                                  SharedResources
                                                      .threadActivityProvider
                                                      .notifier,
                                                )
                                                .state = true;
                                            try {
                                              await ref
                                                  .read(
                                                    SharedResources
                                                        .locationRepositoryProvider,
                                                  )
                                                  .assignManager(
                                                    location.id,
                                                    employeesController
                                                        .value!
                                                        .id,
                                                  );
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
                                                'Error occurred while trying to update location: $e',
                                              );
                                            } finally {
                                              ref
                                                  .read(
                                                    SharedResources
                                                        .threadActivityProvider
                                                        .notifier,
                                                  )
                                                  .state = false;
                                              if (context.mounted) {
                                                Navigator.of(context).pop();
                                              }
                                              ref.invalidate(
                                                SharedResources
                                                    .locationsNotifierProvider,
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                      title: Column(
                                        children: [
                                          Text('Assign Manager'),
                                          SizedBox(height: 7),
                                        ],
                                      ),
                                      body: SizedBox(
                                        width: 400,
                                        child: Form(
                                          key: formKey,
                                          child: FSelect<UserProfile>.search(
                                            clearable: true,
                                            hint: 'Select new manager',
                                            description: Text(
                                              'This manager will be responsible for handling all products for this location',
                                            ),
                                            control: FSelectControl.managed(
                                              controller: employeesController,
                                            ),
                                            filter: (query) => employees.where(
                                              (e) => e.fullName!
                                                  .toLowerCase()
                                                  .contains(query.toLowerCase()),
                                            ),
                                            items: {
                                              for (var employee in employees)
                                                employee.fullName ??
                                                        employee.email:
                                                    employee,
                                            },
                                            validator: (value) {
                                              if ((value != null &&
                                                      value.role ==
                                                          'SUPER_ADMIN')) {
                                                return 'This user is a Super Admin and cannot be assigned to a location';
                                              }
                                              if (SharedResources.managerProfile?.role != 'SUPER_ADMIN' && (value != null &&
                                                  value.role == 'ADMIN')) {
                                                return 'You are not authorized to assign this user to a location';
                                              }
                                              if (value != null &&
                                                  value.role == 'CLERK') {
                                                return 'This operator has already been assigned to a location. Please reassign a new clerk to that location to free up this operator';
                                              }
                                              return null;
                                            },
                                            autovalidateMode:
                                                AutovalidateMode.onUserInteraction,
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                          FItemGroup(
                            children: [FItem(title: Text('Update Location'))],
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
                          builder: (l) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                            l.name,
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          )),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Location Type',
                          builder: (l) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                            l.locationType ?? 'N/A',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          )),
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Address',
                          builder: (l) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                            '${l.address['street']}, ${l.address['city']}, ${l.address['state']}, ${l.address['country']}, ${l.address['zip']}',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          )),
                          flex: 3,
                        ),
                        InteractiveTableColumn(
                          title: 'Manager',
                          builder: (l) {
                            final managerName = employees
                                .firstWhere(
                                  (e) => e.id == l.managerId,
                                  orElse: () => UserProfile.empty(),
                                )
                                .fullName;
                            return Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                              managerName ?? 'NOT ASSIGNED',
                              style: context.theme.typography.sm.copyWith(
                                color: context.theme.colors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ));
                          },
                          flex: 1,
                        ),
                        InteractiveTableColumn(
                          title: 'Hours of Operation',
                          builder: (l) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                            'WD: ${l.hoursOfOperation['weekdays']}, WE: ${l.hoursOfOperation['weekends']}',
                            style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          )),
                          flex: 2,
                        ),
                        InteractiveTableColumn(
                          title: 'Doing Business As',
                          builder: (l) => Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              l.dba ?? '-',
                              style: context.theme.typography.sm.copyWith(
                              color: context.theme.colors.primary,
                              fontWeight: FontWeight.w500,
                            ),
                          )),
                          flex: 2,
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
