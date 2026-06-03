import 'package:flutter/material.dart';
import 'package:forui/theme.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(color: context.theme.colors.border, height: 30),
    );
  }
}
