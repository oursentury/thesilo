import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/data_services/user_profiles/profile_model.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';

class UserProfiling extends ConsumerStatefulWidget {
  const UserProfiling({super.key});

  @override
  ConsumerState<UserProfiling> createState() => _UserProfilingState();
}

class _UserProfilingState extends ConsumerState<UserProfiling> {
  final _key = GlobalKey<FormState>();
  UserProfile userProfile = UserProfile.empty();
  TextEditingController namesController = TextEditingController();

  @override
  void dispose() {
    namesController.dispose();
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
                    controller: namesController,
                  ),
                  label: null,
                  hint: 'Full name',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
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
                        FIcons.arrowRight,
                        size: 16,
                        color: context.theme.colors.primaryForeground,
                      ),
                      onPress: () async {
                        if (_key.currentState!.validate()) {
                          ref
                                  .read(
                                    SharedResources
                                        .threadActivityProvider
                                        .notifier,
                                  )
                                  .state =
                              true;
                          try {
                            ref
                                    .read(
                                      SharedResources
                                          .threadActivityProvider
                                          .notifier,
                                    )
                                    .state =
                                true;
                            userProfile = userProfile.copyWith(
                              id: ref
                                  .read(SharedResources.supabaseClientProvider)
                                  .auth
                                  .currentUser!
                                  .id,
                              email: ref
                                  .read(SharedResources.supabaseClientProvider)
                                  .auth
                                  .currentUser!
                                  .email,
                              fullName: namesController.text,
                            );
                            await ref
                                .read(SharedResources.supabaseClientProvider)
                                .from('profiles')
                                .insert(userProfile);
                            await Miscellaneous.refreshSession();
                            ref
                                    .read(
                                      SharedResources
                                          .threadActivityProvider
                                          .notifier,
                                    )
                                    .state =
                                false;
                            if (context.mounted) {
                              context.push('/auth/decision/${userProfile.id}');
                            }
                          } catch (e) {
                            if (context.mounted) {
                              showFToast(
                                context: context,
                                title: Text('Operation Failed'),
                                description: Text('Error message: $e'),
                              );
                            }
                            debugPrint(
                              'Error occurred during Operator Registration: $e',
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
