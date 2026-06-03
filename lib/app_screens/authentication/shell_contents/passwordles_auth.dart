import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:forui/forui.dart';
import 'package:email_validator/email_validator.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/helper_functions/authentication.dart';
import 'package:thesilo/shared_resources.dart';

class PasswordlessAuth extends ConsumerStatefulWidget {
  const PasswordlessAuth({super.key});

  @override
  ConsumerState<PasswordlessAuth> createState() => _PasswordlessAuthState();
}

class _PasswordlessAuthState extends ConsumerState<PasswordlessAuth> {
  final _key = GlobalKey<FormState>();
  final authProvider = Provider((ref) => Authentication(ref));
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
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
                SizedBox(
                  width: 300,
                  child: FTextFormField.email(
                    control: FTextFieldControl.managed(
                      controller: _emailController,
                    ),
                    label: null,
                    hint: 'mail@example.com',
                    autovalidateMode: AutovalidateMode.onUnfocus,
                    validator: (value) {
                      if (!EmailValidator.validate(value ?? '')) {
                        return 'please enter a valid email';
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
                        await authentication.beginPasswordlessAuth(
                          _emailController.text,
                        );
                        ref
                                .read(
                                  SharedResources
                                      .threadActivityProvider
                                      .notifier,
                                )
                                .state =
                            false;
                        if (context.mounted) {
                          context.push(
                            '/auth/validation/${_emailController.text}',
                          );
                        }
                      } catch (error) {
                        if (context.mounted) {
                          showFToast(
                            context: context,
                            title: Text('Authentication failed'),
                            description: Text('Error message: $error'),
                          );
                        }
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
