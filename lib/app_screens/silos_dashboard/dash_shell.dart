import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:thesilo/custom_widgets/dash_titlebar.dart';
import 'package:thesilo/helper_functions/authentication.dart';
import 'package:thesilo/shared_resources.dart';
import 'package:updat/updat.dart';
import 'package:updat/updat_window_manager.dart';

class DashShell extends ConsumerStatefulWidget {
  final String version;
  final Widget child;
  const DashShell({super.key, required this.child, required this.version});

  @override
  ConsumerState<DashShell> createState() => _DashShellState();
}

final updateStatusProvider = StateProvider<UpdatStatus>(
  (ref) => UpdatStatus.idle,
);

class _DashShellState extends ConsumerState<DashShell>
    with TickerProviderStateMixin {
  late FPopoverController popoverController;
  Key _updatKey = UniqueKey();
  bool menuShowing = false;

  void _manualCheck({required BuildContext context}) {
    showFToast(context: context, title: Text('Checking for updates...'));
    setState(() {
      _updatKey = UniqueKey(); // This forces UpdatWidget to re-initialize
    });
  }

  String changelog =
      SharedResources.appConfig!['changelog'] ?? 'No changelog available';
  bool showUpdateDialog = true;

  @override
  void initState() {
    super.initState();
    popoverController = FPopoverController(vsync: this, shown: menuShowing);
  }

  @override
  Widget build(BuildContext context) {
    final updateStatus = ref.watch(updateStatusProvider);
    return Scaffold(
      body: Column(
        children: [
          DashTitlebar(
            titleBarButtons: [
              FPopoverMenu(
                control: FPopoverControl.managed(controller: popoverController),
                style: const .delta(maxWidth: 250),
                divider: .full,
                menu: [
                  .group(children: []),
                  .group(
                    children: [
                      .item(
                        title: const Text('Check For Updates'),
                        onPress: () {
                          // 1. Immediately toggle the menu state and hide the overlay
                          popoverController.hide();
                          setState(() => menuShowing = false);

                          // 2. Delay the 'manual check' slightly.
                          // This allows the popover to finish its exit transition
                          // before the UniqueKey() causes the DashShell to rebuild.
                          Future.delayed(const Duration(milliseconds: 200), () {
                            if (context.mounted) _manualCheck(context: context);
                          });
                        },
                      ),
                      .item(
                        title: const Text('View Changelog'),
                        onPress: () async {
                          popoverController.hide();
                          setState(() => menuShowing = false);
                          return showFDialog(
                            context: context,
                            builder: (context, style, animation) => FDialog.adaptive(
                              actions: [
                                FButton(
                                  onPress: () {
                                    setState(() {
                                      Navigator.of(context).pop();
                                    });
                                  },
                                  child: Text('Close'),
                                ),
                              ],
                              title: Text('Update Changelog'),
                              body: SingleChildScrollView(
                                // Prevents overflow if the changelog is long
                                child: Text(
                                  (changelog)
                                      .replaceAll(
                                        '**',
                                        '',
                                      ) // Remove bold markers
                                      .replaceAll(
                                        '#',
                                        '',
                                      ), // Remove header markers
                                  style: context.theme.typography.sm.copyWith(
                                    height:
                                        1.5, // Improves readability with better line spacing
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  .group(
                    children: [
                      .item(
                        title: Text(
                          'Sign Out',
                          style: context.theme.typography.sm.copyWith(
                            color: context.theme.colors.destructive,
                          ),
                        ),
                        onPress: () async {
                          popoverController.hide();
                          setState(() => menuShowing = false);

                          // Auth usually involves navigation; no delay needed as the route pops
                          await Authentication.signOut(
                            ref,
                            ref.read(SharedResources.supabaseClientProvider),
                          );
                          context.mounted
                              ? context.go("/auth/passwordless")
                              : null;
                        },
                      ),
                    ],
                  ),
                ],
                menuBuilder: (context, controller, menu) => menu!,
                builder: (context, controller, child) => child!,
                child: FButton(
                  variant: .ghost,
                  onPress: () async {
                    menuShowing
                        ? await popoverController.show()
                        : await popoverController.hide();
                    setState(() {
                      menuShowing = !menuShowing;
                    });
                  },
                  child: Icon(FIcons.menu),
                ),
              ),
            ],
          ),
          Expanded(
            child: UpdatWindowManager(
              key: _updatKey,
              appName: 'The Silo',
              // Use a version provider or static variable from main
              currentVersion: widget.version,
              getLatestVersion: () async {
                final data = await ref
                    .read(SharedResources.supabaseClientProvider)
                    .from('app_config')
                    .select('latest_version')
                    .single();
                return data['latest_version'] as String;
              },
              getBinaryUrl: (version) async {
                final data = await ref
                    .read(SharedResources.supabaseClientProvider)
                    .from('app_config')
                    .select('download_url')
                    .single();
                return data['download_url'] as String;
              },
              getChangelog: (_, _) async {
                final data = await ref
                    .read(SharedResources.supabaseClientProvider)
                    .from('app_config')
                    .select('changelog')
                    .single();
                changelog = data['changelog'] as String;
                return changelog;
              },
              openOnDownload: false,
              launchOnExit: false,
              callback: (status) {
                Future.microtask(() {
                  if (mounted) {
                    ref.read(updateStatusProvider.notifier).state = status;
                  }
                });
              },
              updateChipBuilder:
                  ({
                    required context,
                    required latestVersion,
                    required startUpdate,
                    required appVersion,
                    required checkForUpdate,
                    required dismissUpdate,
                    required launchInstaller,
                    required openDialog,
                    required status, // This holds the real-time download data
                  }) {
                    // 1. Handle Loading/Error state
                    if (latestVersion == null) {
                      return const SizedBox.shrink();
                    }

                    // 2. Parse Versions
                    final latest = Version.parse(latestVersion);
                    final current = Version.parse(appVersion);

                    // 3. Check specific statuses from the 'updat' package
                    // 'DownloadProgressStatus' means the bits are moving!

                    if (latest > current) {
                      return FToast(
                        title: updateStatus == UpdatStatus.readyToInstall
                            ? Text('Ready to Install')
                            : Text(
                                updateStatus == UpdatStatus.downloading
                                    ? 'Downloading Update...'
                                    : 'Update Available',
                              ),
                        description: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              updateStatus == UpdatStatus.downloading
                                  ? 'Downloading...'
                                  : 'Version $latestVersion is ready.',
                            ),
                            if (updateStatus == UpdatStatus.downloading) ...[
                              const SizedBox(height: 8),
                              // Use the Forui progress bar we discussed!
                              updateStatus != UpdatStatus.error
                                  ? SizedBox(width: 150, child: FProgress())
                                  : Text('Error downloading update'),
                            ],
                          ],
                        ),
                        suffix: FButton(
                          // Change action based on status
                          onPress: updateStatus == UpdatStatus.downloading
                              ? null // Disable button while downloading
                              : updateStatus == UpdatStatus.readyToInstall
                              ? launchInstaller
                              : startUpdate,

                          child: Text(
                            updateStatus == UpdatStatus.downloading
                                ? 'Please wait...'
                                : updateStatus == UpdatStatus.readyToInstall
                                ? 'Install'
                                : 'Update',
                          ),
                        ),
                      );
                    }

                    return const SizedBox.shrink();
                  },
              updateDialogBuilder:
                  ({
                    required context,
                    required latestVersion,
                    required changelog,
                    required startUpdate,
                    required appVersion,
                    required checkForUpdate,
                    required dismissUpdate,
                    required launchInstaller,
                    required openDialog,
                    required status,
                  }) async {
                    return await showFDialog(
                      context: context,
                      builder: (context, style, animation) => FDialog(
                        style: style,
                        animation: animation,
                        direction: Axis.vertical,
                        title: const Text('Update Available'),
                        body: Text(changelog ?? 'No changelog available'),
                        actions: [
                          FButton(
                            variant: .outline,
                            onPress: dismissUpdate,
                            child: Text('Later'),
                          ),
                          FButton(onPress: startUpdate, child: Text('Update')),
                        ],
                      ),
                    );
                  },
              child: Column(
                children: [
                  Expanded(
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [widget.child],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
