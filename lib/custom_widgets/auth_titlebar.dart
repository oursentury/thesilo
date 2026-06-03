import 'dart:io';

import 'package:flutter/material.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:window_manager/window_manager.dart';
import 'package:forui/forui.dart';

class AuthTitlebar extends StatelessWidget {
  const AuthTitlebar({super.key});
  @override
  Widget build(BuildContext context) {
    final shell = context.theme.extension<Shell>();
    final titleBar = context.theme.extension<TitleBar>();
    return Container(
      height: titleBar.height,
      color: shell.color,
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: DragToMoveArea(
              child: Container(
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 10),
              ),
            ),
          ),
          Container(
            alignment: Alignment.center,
            child: FButton.icon(
              variant: .ghost,
              child: const Icon(FIcons.circleX, size: 18),
              onPress: () async {
                // Prevent multiple clicks which cause the 0xc000041d reentrancy crash
                if (!context.mounted) return;

                try {
                  // 1. Unregister any existing listeners if you have them
                  // windowManager.removeListener(yourListener);

                  // 2. Kill the "Prevent Close" flag immediately
                  await windowManager.setPreventClose(false);

                  // 3. IMPORTANT: Use a slight delay or 'focus' to ensure the
                  // Win32 message loop is ready for the close command.
                  await windowManager.focus();

                  // 4. Close the app
                  await windowManager.destroy(); // Use destroy() instead of close() for a hard exit
                } catch (e) {
                  // If it fails, just exit the process to avoid the DLL crash
                  exit(0);
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
