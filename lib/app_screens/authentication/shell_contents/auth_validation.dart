import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart'; // ← changed import
import 'package:thesilo/helper_functions/authentication.dart';
import 'package:thesilo/shared_resources.dart';

class AuthValidation extends ConsumerStatefulWidget {
  final String userEmail;
  const AuthValidation({super.key, required this.userEmail});

  @override
  ConsumerState<AuthValidation> createState() => _AuthValidationState();
}

class _AuthValidationState extends ConsumerState<AuthValidation> {
  final _key = GlobalKey<FormState>();
  final authProvider = Provider((ref) => Authentication(ref));
  final TextEditingController _tokenController = TextEditingController();

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Authentication authentication = ref.read(authProvider);
    return Form(
      key: _key,
      child: Container(
        alignment: Alignment.center,
        color: context.theme.colors.background,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 20,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SvgPicture.asset(
                'assets/thesilo_logo.svg',
                height: 24,
                width: 106,
              ),
            ),
            Row(
              spacing: 10,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FButton.icon(
                  child: Icon(
                    FIcons.arrowLeft,
                    size: 16,
                    color: context.theme.colors.primary,
                  ),
                  onPress: () {
                    context.pop(); // ← kept pop (works with go_router too)
                  },
                ),
                SizedBox(
                  width: 300,
                  child: FTextFormField.email(
                    control: FTextFieldControl.managed(
                      controller: _tokenController,
                    ),
                    label: null,
                    hint: '8-digit code',
                    validator: (value) {
                      if (value == null || value.isEmpty || value.length != 8) {
                        return 'the token is invalid';
                      }
                      return null;
                    },
                  ),
                ),
                FButton.icon(
                  variant: .fuchsia,
                  child: Icon(
                    FIcons.arrowRight,
                    size: 16,
                    color: context.theme.colors.primaryForeground,
                  ),
                  onPress: () async {
                    if (_key.currentState!.validate()) {
                      ref
                              .read(
                                SharedResources.threadActivityProvider.notifier,
                              )
                              .state =
                          true;
                      try {
                        await authentication.validateAuthentication(
                          email: widget.userEmail,
                          token: _tokenController.text.trim(),
                        );
                        final result = await authentication
                            .checkAuthorizationLevel();
                        switch (result) {
                          case Role.clerk:
                            ref
                                    .read(
                                      SharedResources
                                          .threadActivityProvider
                                          .notifier,
                                    )
                                    .state =
                                false;
                            final profile = await ref
                                .read(SharedResources.profileRepositoryProvider)
                                .getCurrentProfile();
                            SharedResources.managerProfile = profile;

                            if (profile != null) {
                              SharedResources.managerLocation = await ref
                                  .read(
                                    SharedResources.locationRepositoryProvider,
                                  )
                                  .getManagerLocation(profile.id);
                              SharedResources.managerCompany = await ref
                                  .read(
                                    SharedResources.companyRepositoyProvider,
                                  )
                                  .getMyCompany(profile.companyId!);
                              SharedResources.managerCompanySetting = await ref
                                  .read(
                                    SharedResources.settingsRepositoryProvider,
                                  )
                                  .getCompanySettings(profile.companyId!);
                              SharedResources.managerSettings = await ref
                                  .read(
                                    SharedResources
                                        .profileSettingsRepositoryProvider,
                                  )
                                  .getUserSettings(profile.id);
                            }
                            SharedResources.appConfig = await ref
                                .read(SharedResources.supabaseClientProvider)
                                .from('app_config')
                                .select()
                                .single();
                            if (context.mounted) {
                              context.go(
                                '/clerk/stock-tracking',
                              ); // ← updated path
                            }
                            break;
                          case Role.admin:
                            ref
                                    .read(
                                      SharedResources
                                          .threadActivityProvider
                                          .notifier,
                                    )
                                    .state =
                                false;

                            final profile = await ref
                                .read(SharedResources.profileRepositoryProvider)
                                .getCurrentProfile();
                            SharedResources.managerProfile = profile;

                            if (profile != null) {
                              SharedResources.managerCompany = await ref
                                  .read(
                                    SharedResources.companyRepositoyProvider,
                                  )
                                  .getMyCompany(profile.companyId!);
                              SharedResources.managerCompanySetting = await ref
                                  .read(
                                    SharedResources.settingsRepositoryProvider,
                                  )
                                  .getCompanySettings(profile.companyId!);
                              SharedResources.managerSettings = await ref
                                  .read(
                                    SharedResources
                                        .profileSettingsRepositoryProvider,
                                  )
                                  .getUserSettings(profile.id);
                            }
                            SharedResources.appConfig = await ref
                                .read(SharedResources.supabaseClientProvider)
                                .from('app_config')
                                .select()
                                .single();
                            if (context.mounted) {
                              context.go('/admin/locations'); // ← updated path
                            }
                            break;
                          case Role.guest:
                            ref
                                    .read(
                                      SharedResources
                                          .threadActivityProvider
                                          .notifier,
                                    )
                                    .state =
                                false;
                            if (context.mounted) {
                              context.go('/unauthorized'); // ← updated path
                            }
                            break;
                          case Role.superAdmin:
                            ref
                                    .read(
                                      SharedResources
                                          .threadActivityProvider
                                          .notifier,
                                    )
                                    .state =
                                false;
                            if (context.mounted) {
                              context.go('/admin/locations'); // ← updated path
                            }
                            break;
                          case Role.unauthorized:
                            final currentProfile = await ref
                                .read(SharedResources.profileRepositoryProvider)
                                .getCurrentProfile();
                            ref
                                    .read(
                                      SharedResources
                                          .threadActivityProvider
                                          .notifier,
                                    )
                                    .state =
                                false;
                            if (currentProfile != null &&
                                currentProfile.fullName != null &&
                                currentProfile.fullName!.isNotEmpty) {
                              if (context.mounted) {
                                context.go(
                                  '/auth/decision/${currentProfile.id}',
                                ); // ← updated path
                              }
                            } else {
                              if (context.mounted) {
                                context.go(
                                  '/auth/user-profiling',
                                ); // ← updated path
                              }
                            }
                            break;
                        }
                      } catch (e) {
                        if (context.mounted) {
                          showFToast(
                            context: context,
                            title: const Text('Validation failed'),
                            description: Text('Error message: $e'),
                          );
                        }
                        debugPrint(
                          'Error occurred during OTP verification: $e',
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
          ],
        ),
      ),
    );
  }
}
