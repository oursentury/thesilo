import 'package:flutter/material.dart';
import 'package:forui/theme.dart';
import 'package:lottie/lottie.dart';

class LockedThread extends StatelessWidget {
  const LockedThread({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: context.theme.colors.background,
      child: Center(
        child: Lottie.asset('assets/animations/locked_thread.json', height: 120, width: 120)
      ),
    );
  }
}
