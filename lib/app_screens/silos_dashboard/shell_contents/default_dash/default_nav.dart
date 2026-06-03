import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/custom_widgets/nav_sidebar.dart';
import 'package:thesilo/shared_resources.dart';

class DefaultNavShell extends ConsumerStatefulWidget {
  final Widget child;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const DefaultNavShell({
    super.key,
    required this.child,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  ConsumerState<DefaultNavShell> createState() => _DefaultNavShellState();
}

class _DefaultNavShellState extends ConsumerState<DefaultNavShell> {
  final double closedWidth = 80;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topLeft,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(width: closedWidth),
            Expanded(child: widget.child),
          ],
        ),
        NavSidebar(
          groups: getSidebarNavigation(ref),
          closedWidth: closedWidth,
          selectedIndex: widget.selectedIndex,              // ← highlight active item
          onItemSelected: widget.onDestinationSelected,     // ← navigate when tapped
          footer: SidebarItemData(
            label: 'Your Profile',
            icon: FIcons.circleUserRound,
            path: '/clerk/profile',
            guard: (ref) => true,
          ),
        ),
      ],
    );
  }
}

// ────────────────────────────────────────────────────────────────
// Sidebar configuration (updated paths for go_router)
// ────────────────────────────────────────────────────────────────

List<SidebarGroup> getSidebarNavigation(WidgetRef ref) {
  final isClerk = ref.watch(SharedResources.clerkRoleProvider.notifier).state;
  final isBranch = SharedResources.managerLocation!.locationType == 'Branch';

  return [
    SidebarGroup(
      title: 'TRANSACTIONS',
      items: [
        SidebarItemData(
          label: 'Product Sales',
          icon: FIcons.receiptPoundSterling,
          path: '/clerk/product-sales',
          guard: (ref) => isClerk && isBranch,
        ),
        SidebarItemData(
          label: 'Customers',
          icon: FIcons.contact,
          path: '/clerk/customers',
          guard: (ref) => isClerk && isBranch,
        ),
        SidebarItemData(
          label: 'Return Inwards',
          icon: FIcons.receiptText,
          path: '/clerk/returns-inward',
          guard: (ref) => isClerk && isBranch,
        ),
      ],
    ),
    SidebarGroup(
      title: 'INTERNAL',
      items: [
        SidebarItemData(
          label: 'Stock Transfers',
          icon: FIcons.clipboardList,
          path: '/clerk/stock-transfers',
          guard: (ref) => isClerk,
        ),
        SidebarItemData(
          label: 'Pending Transfers',
          icon: FIcons.clipboardPaste,
          path: '/clerk/pending-transfers',
          guard: (ref) => isClerk,
          badge: ref.watch(SharedResources.transferBadgeProvider).value?.toString(),
        ),
      ],
    ),
    SidebarGroup(
      title: 'INVENTORY',
      items: [
        SidebarItemData(
          label: 'Stock Tracking',
          icon: FIcons.warehouse,
          path: '/clerk/stock-tracking',
          guard: (ref) => isClerk,
        ),
      ],
    ),
  ];
}
