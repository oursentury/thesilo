import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:thesilo/theme/theme_extensions.dart';
class SidebarItemData {
  final String label;
  final IconData icon;
  final String path;
  final bool Function(WidgetRef ref) guard;
  final String? badge; // Add this

  SidebarItemData({
    required this.label,
    required this.icon,
    required this.path,
    required this.guard,
    this.badge, // Add this
  });
}

class SidebarGroup {
  final String? title;
  final List<SidebarItemData> items;

  SidebarGroup({this.title, required this.items});
}

class NavSidebar extends ConsumerStatefulWidget {
  final double closedWidth;
  final List<SidebarGroup> groups;
  final SidebarItemData? footer;
  final int? selectedIndex; // optional: if parent wants to control highlight
  final ValueChanged<int>?
  onItemSelected; // optional: if parent wants to handle taps

  const NavSidebar({
    super.key,
    required this.groups,
    this.footer,
    this.closedWidth = 80,
    this.selectedIndex,
    this.onItemSelected,
  });

  @override
  ConsumerState<NavSidebar> createState() => _NavSidebarState();
}

class _NavSidebarState extends ConsumerState<NavSidebar> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {

    final List<SidebarItemData> allVisibleItems = [];
    for (final group in widget.groups) {
      final visible = group.items.where((i) => i.guard(ref)).toList();
      allVisibleItems.addAll(visible);
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: context.theme.colors.background,
          border: Border(right: BorderSide(color: context.theme.colors.border)),
        ),
        constraints: BoxConstraints(
          minWidth: 80,
          maxWidth: _isHovered ? 400 : 80,
          minHeight: MediaQuery.of(context).size.height - 42,
        ),
        child: IntrinsicWidth(
          child: Column( // Use a Column as the primary layout
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Scrollable part takes all available space
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 16),
                      ...widget.groups.map((group) {
                        final visibleItems = group.items
                            .where((i) => i.guard(ref))
                            .toList();
                        if (visibleItems.isEmpty) return const SizedBox.shrink();

                        final groupStartIndex = allVisibleItems.indexWhere(
                          (i) => visibleItems.contains(i),
                        );

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Divider(),
                            const SizedBox(height: 4),
                            if (_isHovered && group.title != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  group.title!.toUpperCase(),
                                  style: context.theme.typography.xs.copyWith(
                                    color: context.theme
                                        .extension<Accent>()
                                        .color.withValues(alpha: 0.6),
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.clip,
                                  softWrap: false,
                                ),
                              ),
                            const SizedBox(height: 4),
                            const Divider(),
                            ...visibleItems.asMap().entries.map((entry) {
                              final localIndex = entry.key;
                              final item = entry.value;
                              final globalIndex = groupStartIndex + localIndex;

                              return _SidebarTile(
                                item: item,
                                isExpanded: _isHovered,
                                isSelectedOverride: widget.selectedIndex == globalIndex,
                                onTapOverride: widget.onItemSelected != null
                                    ? () => widget.onItemSelected!(globalIndex)
                                    : null,
                              );
                            }),
                          ],
                        );
                      }),
                    ],
                  ),
                ),
              ),

              // 2. Footer part sits outside Expanded, pinned to bottom
              if (widget.footer != null)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Divider(),
                    _SidebarTile(
                      item: widget.footer!,
                      isExpanded: _isHovered,
                      isSelectedOverride: widget.selectedIndex == allVisibleItems.length,
                      onTapOverride: widget.onItemSelected != null
                          ? () => widget.onItemSelected!(allVisibleItems.length)
                          : null,
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final SidebarItemData item;
  final bool isExpanded;
  final bool? isSelectedOverride;
  final VoidCallback? onTapOverride;

  const _SidebarTile({
    required this.item,
    required this.isExpanded,
    this.isSelectedOverride,
    this.onTapOverride,
  });

  @override
  Widget build(BuildContext context) {
    final bool isSelected = isSelectedOverride ?? false;
    final hasBadge = item.badge != null && item.badge!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: FButton(
        variant: isSelected ? FButtonVariant.secondary : FButtonVariant.ghost,
        onPress: onTapOverride ?? () => context.go(item.path),
        // When expanded, we put the label AND the badge in the suffix
        suffix: isExpanded
            ? Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.label,
                        overflow: TextOverflow.ellipsis,
                        softWrap: false,
                        style: context.theme.typography.sm.copyWith(
                          color: isSelected
                              ? context.theme.colors.primary
                              : context.theme.colors.mutedForeground,
                        ),
                      ),
                    ),
                    if (hasBadge)...[
                      SizedBox(width: 10),
                      FBadge(
                        child: Text(item.badge!),
                      ),
                    ],
                  ],
                ),
              )
            : null,
        // When collapsed, we stack the badge on top of the icon
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Icon(
              item.icon,
              size: 18,
              color: isSelected
                  ? context.theme.colors.primary
                  : context.theme.colors.mutedForeground,
            ),
            if (hasBadge && !isExpanded)
              Positioned(
                right: -20,
                top: -12,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: context.theme.colors.background,
                    shape: BoxShape.circle,
                  ),
                  child: FBadge(
                    child: Text(item.badge!, style: context.theme.typography.xs3.copyWith(color: context.theme.colors.primaryForeground)),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
