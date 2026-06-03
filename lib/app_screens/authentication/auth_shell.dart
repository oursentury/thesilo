import 'package:flutter/material.dart';
import 'package:thesilo/custom_widgets/auth_titlebar.dart';

class AuthShell extends StatefulWidget {
  final Widget child;
  const AuthShell({super.key, required this.child});

  @override
  State<AuthShell> createState() => _AuthShellState();
}

class _AuthShellState extends State<AuthShell> {
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      AuthTitlebar(),
      Expanded(child: widget.child)
      ],
    );
  }
}
