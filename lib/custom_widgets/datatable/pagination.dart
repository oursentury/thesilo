import 'package:flutter/cupertino.dart';
import 'package:forui/theme.dart';
import 'package:forui/widgets/button.dart';
import 'package:forui_assets/forui_assets.dart';

List<dynamic> getSiloPageNumbers(int currentPage, int totalPages) {
  if (totalPages <= 1) return [1];

  List<dynamic> pages = [];

  if (totalPages <= 4) {
    pages = List.generate(totalPages, (i) => i + 1);
  } else {
    // If we are at the beginning
    if (currentPage <= 2) {
      pages = [1, 2, 3, '...', totalPages];
    }
    // If we are at the end
    else if (currentPage >= totalPages - 1) {
      pages = [1, '...', totalPages - 2, totalPages - 1, totalPages];
    }
    // If we are in the middle
    else {
      pages = [1, '...', currentPage, currentPage + 1, '...', totalPages];
    }
  }
  return pages;
}

class SiloPagination extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final ValueChanged<int> onPageChanged;

  const SiloPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final pages = getSiloPageNumbers(currentPage, totalPages);
    bool isFirstPage = currentPage == 1;
    bool isLastPage = currentPage == totalPages;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // PREVIOUS
        FButton(
          variant: .ghost,
          onPress: !isFirstPage
              ? () => onPageChanged(currentPage - 1)
              : null,
          suffix: Text(
            'Previous',
            style: TextStyle(color: isFirstPage? context.theme.colors.mutedForeground : context.theme.colors.foreground),
          ),
          child: Icon(
            FIcons.arrowLeft,
            size: 14,
            color: context.theme.colors.foreground,
          ),
        ),

        const SizedBox(width: 12),

        // NUMBERS
        ...pages.map((page) {
          if (page == '...') {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 1),
              child: Text(
                '...',
                style: TextStyle(color: context.theme.colors.mutedForeground),
              ),
            );
          }

          final bool isSelected = page == currentPage;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: SizedBox(
              width: 50, // Keep it square
              height: 50,
              child: FButton(
                // Use secondary or outline for the active page [1]
                variant: isSelected ? .secondary : .ghost,
                onPress: () => onPageChanged(page as int),
                child: Text(
                  '$page',
                  style: context.theme.typography.sm.copyWith(
                    color: isSelected
                        ? context.theme.colors.primary
                        : context.theme.colors.mutedForeground,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }),

        const SizedBox(width: 12),

        // NEXT
        FButton(
          variant: .ghost,
          onPress: !isLastPage
              ? () => onPageChanged(currentPage + 1)
              : null,
          suffix: Icon(FIcons.arrowRight, size: 14),
          child: Text(
            'Next',
            style: TextStyle(color: isLastPage ? context.theme.colors.mutedForeground : context.theme.colors.foreground),
          ),
        ),
      ],
    );
  }
}
