import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/helper_functions/miscellaneous.dart';
import 'package:thesilo/shared_resources.dart';

class DecisionTree extends ConsumerStatefulWidget {
  final String userProfileId;
  const DecisionTree({super.key, required this.userProfileId});

  @override
  ConsumerState<DecisionTree> createState() => _CompanyDecisionScreenState();
}

class _CompanyDecisionScreenState extends ConsumerState<DecisionTree> {
  final TextEditingController _companyCodeController = TextEditingController();
  final _key = GlobalKey<FormState>();

  @override
  void dispose() {
    _companyCodeController.dispose();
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
        spacing: 0,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SvgPicture.asset(
              'assets/thesilo_logo.svg',
              height: 24,
              width: 106,
            ),
          ),
          SizedBox(height: 30),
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
                  context.pop();
                },
              ),
              SizedBox(
                width: 200,
                child: FTextFormField(
                  control: FTextFieldControl.managed(
                    controller: _companyCodeController,
                  ),
                  label: null,
                  hint: 'XXXX-XXXX-XXXX',
                  autovalidateMode: AutovalidateMode.onUnfocus,
                  validator: (value) {
                    if (value == null || value.isEmpty || value.length != 14) {
                      return 'The code does not exist';
                    }
                    return null;
                  },
                ),
              ),
              FButton.icon(
                variant: .fuchsia,
                child: Icon(
                  FIcons.searchCheck,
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
                      debugPrint(
                        'Company code: ${_companyCodeController.text}',
                      );
                      final result = await ref
                          .read(SharedResources.supabaseClientProvider)
                          .rpc(
                            'validate_company_code',
                            params: {
                              'provided_code': _companyCodeController.text,
                            },
                          );
                      debugPrint('Result: $result');

                      await Miscellaneous.refreshSession();
                      ref
                              .read(
                                SharedResources.threadActivityProvider.notifier,
                              )
                              .state =
                          false;
                      if (context.mounted) {
                        context.go('/unauthorized');
                      }
                    } catch (e) {
                      if (context.mounted) {
                        showFToast(
                          context: context,
                          title: Text('Code Validation Failed'),
                          description: Text('Error message: $e'),
                        );
                      }
                      debugPrint('Error occurred during Code Validation: $e');
                    }
                  }
                },
              ),
            ],
          ),
          SizedBox(width: 300, child: FDivider()),
          SizedBox(
            width: 300,
            child: FButton(
              child: Text('Create organization instead'),
              onPress: () {
                context.push('/auth/company/${widget.userProfileId}');
              },
            ),
          ),
        ],
      ),
    ),
  );
}
