import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:lottie/lottie.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:go_router/go_router.dart';

class ServiceUnavailable extends ConsumerWidget {
  const ServiceUnavailable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _pressCounter = 0;
    // 1. Listen for internet restoration automatically
    ref.listen(SharedResources.internetStatusProvider, (prev, next) {
      if (next.value == InternetStatus.connected) {
        // If internet comes back, get out of here automatically
        context.canPop() ? context.pop() : context.go('/admin/locations');
      }
    });

    return Container(
      color: context.theme.colors.background,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Lottie.asset(
              'assets/animations/service_unavailable.json',
              width: 100,
              height: 50,
            ),
            Text(
              '503: Service Unavailable',
              style: context.theme.typography.sm.copyWith(
                color: context.theme.colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 80,
              child: FButton(
                variant: FButtonVariant.outline,
                onPress: () async {
                  // 2. Use ref.read to check current state on demand
                  final status = ref.read(
                    SharedResources.internetStatusProvider,
                  );

                  if (status.value == InternetStatus.connected) {
                    context.canPop()
                        ? context.pop()
                        : context.go('/admin/locations');
                  } else {
                    _pressCounter++;

                    if (_pressCounter > 10) {
                      await ref
                          .read(SharedResources.supabaseClientProvider)
                          .auth
                          .signOut();
                      if (context.mounted) context.go('/auth/passwordless');
                    } else {
                      showFToast(
                        context: context,
                        title: Text('You are still offline! ${10 - _pressCounter} Retries before sign-out'),
                      );
                    }
                  }
                },
                child: Text(
                  'Retry',
                  style: context.theme.typography.sm.copyWith(
                    color: context.theme.colors.primary,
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

int _pressCounter = 0;
