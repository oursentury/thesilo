import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:lottie/lottie.dart';
import 'package:thesilo/helper_functions/authentication.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';

class UnauthorizedScreen extends ConsumerStatefulWidget {
  const UnauthorizedScreen({super.key});

  @override
  ConsumerState<UnauthorizedScreen> createState() => _UnauthorizedScreenState();
}

class _UnauthorizedScreenState extends ConsumerState<UnauthorizedScreen> {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.theme.colors.background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/animations/unauthorized.json',
              width: 100,
              height: 70,
            ),
            Text(
              '401: You have not been authorized to access this service.',
              style: context.theme.typography.sm.copyWith(
                color: context.theme.colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Please, sign-out, contact your administrator and try again.',
              style: context.theme.typography.sm.copyWith(
                color: context.theme.colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: 90,
              child: FButton(
                variant: .outline,
                onPress: () async {
                  ref.read(SharedResources.threadActivityProvider.notifier).state = true;
                  try {
                    await Authentication.signOut(
                      ref,
                      ref.read(SharedResources.supabaseClientProvider),
                    );
                    if (context.mounted) {
                      context.go('/auth/passwordless');
                    }
                  } catch (e) {
                    if (context.mounted) {
                      showFToast(
                        context: context,
                        title: Text('Sign Out Failed'),
                        description: Text('Error message: $e'),
                      );
                    }
                    debugPrint(
                      'Error occurred during Sign Out: $e',
                    );
                  } finally {
                    ref.read(SharedResources.threadActivityProvider.notifier).state = false;
                  }
                },
                child: Text(
                  'Sign Out',
                  style: context.theme.typography.sm.copyWith(
                    color: context.theme.colors.destructive,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
