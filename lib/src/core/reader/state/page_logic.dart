import 'package:t_pdf_reader/t_pdf_reader.dart';

/// page item logic
class PageLogic {
  /// calculateScale
  static double calculateScale({
    required double pageWidth,
    required double maxWidth,
  }) {
    if (pageWidth <= maxWidth) return 1.0;

    return maxWidth / pageWidth;
  }

  /// build ui pages
  static List<PagePos> buildUiPages(
    List<PageSize> pageSizes, {
    required double scale,
    required double spacing,
    required double screenWidth,
  }) {
    List<PagePos> pages = [];

    double pos = 0;
    for (var p in pageSizes) {
      final index = p.pageIndex;
      final w = p.width * scale;
      final h = p.height * scale;
      pages.add(
        .new(
          index: index,
          width: w,
          height: h,
          offsetY: pos,
          offsetX: (screenWidth / 2) - (w / 2),
        ),
      );
      // next offset y
      pos += h + spacing;
    }
    return pages;
  }
  /// getVisiblePages
  static List<PagePos> getVisiblePages({
    required List<PagePos> pages,
    required double scrollOffset,
    required double viewportHeight,
    int preloadCount = 2,
  }) {
    if (pages.isEmpty) return [];

    final viewportEnd = scrollOffset + viewportHeight;

    var low = 0;
    var high = pages.length - 1;
    var startIndex = pages.length;

    // Find first visible page.
    while (low <= high) {
      final mid = low + ((high - low) >> 1);
      final pageEnd = pages[mid].offsetY + pages[mid].height;

      if (pageEnd <= scrollOffset) {
        low = mid + 1;
      } else {
        startIndex = mid;
        high = mid - 1;
      }
    }

    if (startIndex >= pages.length) return [];

    // Find last visible page.
    var endIndex = startIndex;

    for (var i = startIndex; i < pages.length; i++) {
      if (pages[i].offsetY >= viewportEnd) break;
      endIndex = i;
    }

    // Apply preload count.
    startIndex = (startIndex - preloadCount).clamp(0, pages.length - 1);
    endIndex = (endIndex + preloadCount).clamp(0, pages.length - 1);

    return pages.sublist(startIndex, endIndex + 1);
  }
  /// get current page index
  static int? getCurrentPage({
    required List<PagePos> pages,
    required double scrollOffset,
    required double viewportHeight,
  }) {
    if (pages.isEmpty) return null;

    final target = scrollOffset + viewportHeight / 2;

    var low = 0;
    var high = pages.length - 1;

    while (low <= high) {
      final mid = low + ((high - low) >> 1);
      final page = pages[mid];

      final start = page.offsetY;
      final end = start + page.height;

      if (target < start) {
        high = mid - 1;
      } else if (target >= end) {
        low = mid + 1;
      } else {
        return page.index;
      }
    }

    return null;
  }
  /// get page pos
  static PagePos? getPageAtPosition({
    required List<PagePos> pages,
    required double position,
  }) {
    if (pages.isEmpty) return null;

    var low = 0;
    var high = pages.length - 1;

    while (low <= high) {
      final mid = low + ((high - low) >> 1);
      final page = pages[mid];

      final start = page.offsetY;
      final end = start + page.height;

      if (position < start) {
        high = mid - 1;
      } else if (position >= end) {
        low = mid + 1;
      } else {
        return page;
      }
    }

    return null;
  }
}
