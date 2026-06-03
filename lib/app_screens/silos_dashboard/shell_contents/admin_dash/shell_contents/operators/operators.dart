import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/app_screens/locked_thread.dart';
import 'package:thesilo/custom_widgets/datatable/datatable.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/helper_functions/authentication.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class Operators extends ConsumerStatefulWidget {
  const Operators({super.key});

  @override
  ConsumerState<Operators> createState() => _OperatorsState();
}

class _OperatorsState extends ConsumerState<Operators>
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
    final employeesAsync = ref.watch(SharedResources.employeesNotifierProvider);
    final role =
        ref
            .read(SharedResources.supabaseClientProvider)
            .auth
            .currentUser!
            .appMetadata['role']
            ?.toString()
            .toUpperCase() ??
        '';

    final FSelectController<Role> roleController = FSelectController();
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
              spacing: 10,
              children: [
                const SizedBox(width: 10),
                FBreadcrumb(
                  children: [
                    FBreadcrumbItem(onPress: null, child: const Text('The Silo')),
                    FBreadcrumbItem(
                      current: true,
                      onPress: null,
                      child: Text('Operators', style: context.theme.typography.sm
                          .copyWith(
                            color: context.theme
                                .extension<Accent>()
                                .color,
                            fontWeight: FontWeight.w500,
                          ),),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                FButton.icon(
                  onPress: () {
                    setState(() {
                      ref.invalidate(SharedResources.employeesNotifierProvider);
                    });
                  },
                  child: Icon(
                    FIcons.refreshCw,
                    color: context.theme.colors.primary,
                  ),
                ),
              ],
            ),
          ),),
          Expanded(
            child: employeesAsync.when(
              loading: () => LockedThread(),
              error: (error, stack) => Center(child: Text('Error: $error')),
              data: (employees) {
                if (employees.isEmpty) {
                  return const Center(child: Text('No operators found'));
                }
                return InteractiveDataTable<UserProfile>(
                  items: employees,
                  actionsBuilder: (employee) => FPopoverMenu(
                    control: FPopoverControl.managed(),
                    menu: [
                      FItemGroup(
                        children: [
                          FItem(
                            title: const Text('Assign Role'),
                            onPress: () async {
                              _popoverController!.hide();
                              if (employee.role == Role.superAdmin.value) {
                                if (context.mounted) {
                                  showFToast(
                                    context: context,
                                    title: Text('Invalid Action'),
                                    description: Text(
                                      'Super Admin cannot be assigned a role',
                                    ),
                                  );
                                }
                                return;
                              }
                              if (employee.role == Role.clerk.value) {
                                if (context.mounted) {
                                  showFToast(
                                    context: context,
                                    title: Text('Invalid Action'),
                                    description: Text(
                                      'This operator is already a Clerk. To re-assign a role, please reassign a new user to this operator\'s previous location.',
                                    ),
                                  );
                                }
                                return;
                              }
                              showFDialog(
                                useRootNavigator: true,
                                context: context,
                                builder: (context, style, animation) => FDialog(
                                  constraints: BoxConstraints(maxWidth: 400),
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
                                        if (!formKey.currentState!.validate()) {
                                          return;
                                        }
                                        ref
                                                .read(
                                                  SharedResources
                                                      .threadActivityProvider
                                                      .notifier,
                                                )
                                                .state =
                                            true;
                                        try {
                                          await ref
                                              .read(
                                                SharedResources
                                                    .profileRepositoryProvider,
                                              )
                                              .changeUserRole(
                                                newRole:
                                                    roleController.value!.value,
                                                targetUserId: employee.id,
                                              );
                                          ref.invalidate(SharedResources.employeesNotifierProvider);
                                        } catch (e) {
                                          if (context.mounted) {
                                            showFToast(
                                              context: context,
                                              title: Text('Update Error'),
                                              description: Text(
                                                'Error message: $e',
                                              ),
                                            );
                                          }
                                          debugPrint(
                                            'Error occurred while trying to update operator role: $e',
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
                                      Text('Assign Role'),
                                      SizedBox(height: 7),
                                    ],
                                  ),
                                  body: SizedBox(
                                    width: 400,
                                    child: Form(
                                      key: formKey,
                                      child: FSelect<Role>.search(
                                        clearable: true,
                                        hint: 'Select role',
                                        description: Text(
                                          'This is used to control access to the system and assign permissions. Assigning a role will grant the user access to specific features and functionalities within the system. Each role has a set of predefined permissions that determine what actions the user can perform. For example, an admin role might have permissions to create, update, and delete users, while a regular user role might only have permissions to view and edit their own profile. This allows for a more granular control over user access and ensures that only authorized users can perform certain actions.',
                                        ),
                                        control: FSelectControl.managed(
                                          controller: roleController,
                                        ),
                                        items: {
                                          for (var role in Role.values)
                                            role.value: role,
                                        },
                                        validator: (value) {
                                          if (value == null) {
                                            return 'Please select a role to continue';
                                          }
                                          if (value == Role.clerk) {
                                            return 'Clerk roles can only be assigned on the locations page. This role is assigned automatically once assigned to manage a location.';
                                          }
                                          if (role != Role.superAdmin.value &&
                                              (roleController.value ==
                                                  Role.admin)) {
                                            return 'Only super admins can assign admin roles';
                                          }
                                          if (roleController.value ==
                                              Role.superAdmin) {
                                            return 'The "SUPER ADMIN" role cannot be assigned to another user';
                                          }
                                          if ((role != Role.superAdmin.value &&
                                                  roleController.value !=
                                                      Role.admin) &&
                                              (roleController.value ==
                                                      Role.clerk ||
                                                  roleController.value ==
                                                      Role.guest ||
                                                  roleController.value ==
                                                      Role.unauthorized)) {
                                            return 'Only super admins or admins can assign roles';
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
                        children: [
                          FItem(
                            title: Text('Strip Role'),
                            onPress: () => showFDialog(
                              context: context,
                              builder: (context, style, animation) => FDialog(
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
                                      if (role != Role.superAdmin.value ||
                                          employee.role ==
                                              Role.superAdmin.value) {
                                        if (context.mounted) {
                                          showFToast(
                                            context: context,
                                            title: Text('Invalid Action'),
                                            description: Text(
                                              'The Action you are trying to perform is not allowed.',
                                            ),
                                          );
                                        }
                                        return;
                                      }
                                      ref
                                              .read(
                                                SharedResources
                                                    .threadActivityProvider
                                                    .notifier,
                                              )
                                              .state =
                                          true;
                                      try {
                                        await ref
                                            .read(
                                              SharedResources
                                                  .profileRepositoryProvider,
                                            )
                                            .changeUserRole(
                                              newRole: Role.unauthorized.value,
                                              targetUserId: employee.id,
                                            );
                                        ref.invalidate(
                                          SharedResources
                                              .employeesNotifierProvider,
                                        );
                                      } catch (e) {
                                        if (context.mounted) {
                                          showFToast(
                                            context: context,
                                            title: Text('Update Error'),
                                            description: Text(
                                              'Error message: $e',
                                            ),
                                          );
                                        }
                                        debugPrint(
                                          'Error occurred while trying to update operator role: $e',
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
                                title: Text(
                                  'Are You Sure?',
                                  style: context.theme.typography.lg.copyWith(
                                    color: context.theme.colors.destructive,
                                  ),
                                ),
                                body: Text(
                                  'You are about to remove all roles from this user. By doing so they will no longer have access to your company and will be assigned the unauthorized role.',
                                ),
                              ),
                            ),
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
                      title: 'Full Name',
                      builder: (l) => Text(
                        l.fullName ?? 'N/A',
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      flex: 1,
                    ),
                    InteractiveTableColumn(
                      title: 'Email',
                      builder: (l) => Text(
                        l.email,
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      flex: 1,
                    ),
                    InteractiveTableColumn(
                      title: 'Role',
                      builder: (l) => Text(
                        l.role,
                        style: context.theme.typography.sm.copyWith(
                          color: context.theme.colors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      flex: 1,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
