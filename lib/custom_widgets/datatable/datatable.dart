import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:thesilo/custom_widgets/datatable/pagination.dart';
import 'package:thesilo/theme/theme_extensions.dart';

class InteractiveTableRow extends StatefulWidget {
  final List<Widget> children;
  final VoidCallback onTap;
  final Widget? actions; // Added for the 3-dot Popover
  final Color backgroundColor;

  const InteractiveTableRow({
    super.key,
    required this.children,
    required this.onTap,
    this.actions, // Optional action button
    this.backgroundColor = Colors.transparent,
  });

  @override
  State<InteractiveTableRow> createState() => _InteractiveTableRowState();
}

class _InteractiveTableRowState extends State<InteractiveTableRow> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final Color rowColor = _isHovered
        ? context.theme.colors.secondary
        : widget.backgroundColor;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          decoration: BoxDecoration(
            color: rowColor,
            border: Border(
              bottom: BorderSide(
                color: context.theme.colors.primary.withAlpha(25),
                width: 1,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
          child: Row(
            children: [
              // 1. The data columns
              ...widget.children,

              // 2. The 3-dot action button (Trailing)
              if (widget.actions != null)
                SizedBox(
                  width: 32, // Fixed width for the action area
                  child: widget.actions,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class InteractiveTableColumn<T> {
  final String title;
  final int flex;
  final Widget Function(T item) builder;

  InteractiveTableColumn({
    required this.title,
    this.flex = 1,
    required this.builder,
  });
}

class InteractiveDataTable<T> extends StatefulWidget {
  final List<T> items;
  final List<InteractiveTableColumn<T>> columns;
  final int itemsPerPage;
  final Function(T item)? onTap;
  // Change this to actionsBuilder for the 3-dot solution
  final Widget Function(T item)? actionsBuilder;

  const InteractiveDataTable({
    super.key,
    required this.items,
    required this.columns,
    this.itemsPerPage = 50,
    this.onTap,
    this.actionsBuilder, // New field
  });

  @override
  State<InteractiveDataTable<T>> createState() =>
      _InteractiveDataTableState<T>();
}

class _InteractiveDataTableState<T> extends State<InteractiveDataTable<T>> {
  late PageController _pageController;
  late FPaginationController _paginationController;

  @override
  void initState() {
    super.initState();
    final totalPages = (widget.items.length / widget.itemsPerPage).ceil();
    _pageController = PageController();
    _paginationController = FPaginationController(pages: totalPages);

    _pageController.addListener(() {
        if (_pageController.hasClients) {
          setState(() {});
        }
      });
  }

  void _handlePageChange(int page) {
    // Logic from your inspiration code for smooth transitions
    final old = _pageController.page?.round();
    if (old != page) {
      if (page == (old ?? 0) + 1 || page == (old ?? 0) - 1) {
        _pageController.animateToPage(
          page,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      } else {
        _pageController.jumpToPage(page);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _paginationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = (widget.items.length / widget.itemsPerPage).ceil();

    int currentPage = 1;
      if (_pageController.hasClients && _pageController.page != null) {
        currentPage = _pageController.page!.round() + 1;
      }

    return Column(
      children: [
        const Divider(height: 1, thickness: 1),
        // 1. HEADER (Static)
        _buildHeader(context),
        const Divider(height: 1, thickness: 1),

        // 2. BODY (Paginated via PageView)
        Expanded(
          child: PageView.builder(
            //physics: const NeverScrollableScrollPhysics(),
            controller: _pageController,
            itemCount: totalPages,
            onPageChanged: (page) => _paginationController.value = page,
            itemBuilder: (context, pageIndex) {
              // Calculate which slice of items to show on this page
              final start = pageIndex * widget.itemsPerPage;
              final end = (start + widget.itemsPerPage) < widget.items.length
                  ? (start + widget.itemsPerPage)
                  : widget.items.length;
              final pageItems = widget.items.sublist(start, end);

              return ListView.builder(
                itemCount: pageItems.length,
                itemBuilder: (context, index) {
                  final item = pageItems[index];
                  return InteractiveTableRow(
                    backgroundColor: index.isEven
                        ? Colors.transparent
                        : context.theme
                              .extension<SiloTables>()
                              .alternatingColor, // Very subtle tint
                    onTap: () => widget.onTap?.call(item),
                    actions: widget.actionsBuilder?.call(item),
                    children: widget.columns
                        .map(
                          (col) => Expanded(
                            flex: col.flex,
                            child: col.builder(item),
                          ),
                        )
                        .toList(),
                  );
                },
              );
            },
          ),
        ),

        // 3. FOOTER (Pagination Controls)
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: SiloPagination(
            // We get the current page from the PageController
            currentPage: currentPage,
            totalPages: totalPages,
            onPageChanged: (page) => _handlePageChange(page - 1), // -1 because PageView is 0-indexed
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          ...widget.columns
              .map(
                (col) => Expanded(
                  flex: col.flex,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Text(
                    col.title.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: context.theme
                          .extension<Accent>()
                          .color,
                    ),
                  )),
                ),
              ),

          // Add this spacer so headers align with data when 3-dots are present
          if (widget.actionsBuilder != null) const SizedBox(width: 32),
        ],
      ),
    );
  }
}
