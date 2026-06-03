import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:thesilo/theme/theme_extensions.dart';
import 'package:window_manager/window_manager.dart';
import 'package:forui/forui.dart';
import 'package:flutter_svg/flutter_svg.dart';

class DashTitlebar extends ConsumerStatefulWidget {
  final List<Widget>? titleBarButtons;
  const DashTitlebar({super.key, this.titleBarButtons});
  @override
  ConsumerState<DashTitlebar> createState() => _DashTitlebarState();
}

class _DashTitlebarState extends ConsumerState<DashTitlebar> {
  bool _isMaximized = false;
  @override
  Widget build(BuildContext context) {
    final shell = context.theme.extension<Shell>();
    final titleBar = context.theme.extension<TitleBar>();
    return Container(
      height: titleBar.height,
      color: shell.color,
      child: Row(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SvgPicture.asset(
              'assets/thesilo_logo.svg',
              height: 14,
              width: 61,
            ),
          ),
          SizedBox(width: 2),
          ...?widget.titleBarButtons,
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
              child: const Icon(FIcons.panelBottom, size: 18),
              onPress: () => windowManager.minimize(),
            ),
          ),
          SizedBox(width: 10),
          Container(
            alignment: Alignment.center,
            child: FButton.icon(
              variant: .ghost,
              child: Icon(
                _isMaximized ? FIcons.panelTopDashed : FIcons.panelTop,
                size: 18,
              ),
              onPress: () async {
                if (await windowManager.isMaximized()) {
                  await windowManager.unmaximize();
                  setState(() {
                    _isMaximized = false;
                  });
                } else {
                  await windowManager.maximize();
                  setState(() {
                    _isMaximized = true;
                  });
                }
              },
            ),
          ),
          SizedBox(width: 10),
          Container(
            alignment: Alignment.center,
            child: FButton.icon(
              variant: .ghost,
              child: const Icon(FIcons.circleX, size: 18),
              onPress: () async {
                try {
                  final statusMessage = ValueNotifier<String>(
                    'Detaching instance...',
                  );
                  final client = ref.read(
                    SharedResources.supabaseClientProvider,
                  );

                  showFToast(
                    context: context,
                    alignment: FToastAlignment.topRight,
                    duration: const Duration(seconds: 5),
                    title: ValueListenableBuilder<String>(
                      valueListenable: statusMessage,
                      builder: (context, message, _) => Text(message),
                    ),
                    suffixBuilder: (context, entry) =>
                        const FCircularProgress(),
                  );

                  // --- Step 1: Detach Realtime ---
                  // If you are using supabase.channel(...).subscribe()
                  await client.removeAllChannels();

                  await Future.delayed(const Duration(seconds: 1));
                  statusMessage.value = 'Flushing offline data...';

                  // --- Step 2: Clear Auth Session (Optional/Safe) ---
                  // This ensures no ghost sessions remain in memory
                  // await supabase.auth.signOut();

                  await Future.delayed(const Duration(seconds: 1));
                  statusMessage.value = 'Shutting Engine down...';

                  // --- Step 3: Dispose Client ---
                  // In most Flutter apps, the client is a singleton,
                  // but you can call dispose if your implementation supports it.
                  await client.dispose();

                  await Future.delayed(const Duration(seconds: 2));
                  await windowManager.close();
                } catch (e) {
                  debugPrint(e.toString());
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
