import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/custom_widgets/nav_sidebar.dart';
import 'package:thesilo/shared_resources.dart';

class AdminNavShell extends ConsumerStatefulWidget {
  final Widget child;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  const AdminNavShell({
    super.key,
    required this.child,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  @override
  ConsumerState<AdminNavShell> createState() => _AdminNavShellState();
}

class _AdminNavShellState extends ConsumerState<AdminNavShell> {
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
          selectedIndex: widget.selectedIndex,              // ← pass it down
          onItemSelected: widget.onDestinationSelected,     // ← pass callback
          footer: SidebarItemData(
            label: 'Your Profile',
            icon: FIcons.circleUserRound,
            path: '/admin/profile',
            guard: (ref) => true,
          ),
        ),
      ],
    );
  }
}

// Keep your existing getSidebarNavigation function
// (you may want to filter items based on guards later)
List<SidebarGroup> getSidebarNavigation(WidgetRef ref) {
  final isAdministrator = ref.watch(SharedResources.adminRoleProvider.notifier).state;
  final isSuperAdministrator = ref.watch(SharedResources.superAdminRoleProvider.notifier).state;

  return [
    SidebarGroup(
      title: 'ADMINISTRATION',
      items: [
        SidebarItemData(
          label: 'Locations',
          icon: FIcons.building,
          path: '/admin/locations',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Operators',
          icon: FIcons.userCog,
          path: '/admin/operators',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Settings',
          icon: FIcons.settings,
          path: '/admin/settings',
          guard: (ref) => isSuperAdministrator,
        ),
      ],
    ),
    SidebarGroup(
      title: 'Inventory',
      items: [
        SidebarItemData(
          label: 'Suppliers',
          icon: FIcons.contact,
          path: '/admin/suppliers',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Purchase Orders',
          icon: FIcons.receiptText,
          path: '/admin/purchase-orders',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Categories',
          icon: FIcons.notebookTabs,
          path: '/admin/categories',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Products',
          icon: FIcons.notebookText,
          path: '/admin/products',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Return Outwards',
          icon: FIcons.receiptText,
          path: '/admin/returns-outward',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Stock Available',
          icon: FIcons.notebook,
          path: '/admin/stock-available',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Adjustments',
          icon: FIcons.slidersVertical,
          path: '/admin/adjustments',
          guard: (ref) => isAdministrator,
        ),
      ],
    ),
    SidebarGroup(
      title: 'MONITORING',
      items: [
        SidebarItemData(
          label: 'Sales',
          icon: FIcons.receiptPoundSterling,
          path: '/admin/sales',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Customers',
          icon: FIcons.user,
          path: '/admin/customers',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Transfers',
          icon: FIcons.bookText,
          path: '/admin/transfers',
          guard: (ref) => isAdministrator,
        ),
        SidebarItemData(
          label: 'Dashboard',
          icon: FIcons.layoutDashboard,
          path: '/admin/dashboard',
          guard: (ref) => isAdministrator,
        ),
      ],
    ),
  ];
}
