part of '../t_pdf_reader.dart';

///reader state
class PdfReaderState {
  /// reader loading
  bool isLoading = false;

  /// reader error
  bool isError = false;

  /// reader error message
  String err = '';

  /// page state
  PageState pageState = .new();

  /// scroll bar drag
  bool scrollDragging = false;

  /// zoom or scale
  double zoom = 0.9;

  /// max zoom
  double maxZoom = 5;

  /// min zoom
  double minZoom = 0.3;

  /// max screen height
  double screenHeight = 0;

  /// max screen width
  double screenWidth = 0;

  /// current page start=1
  int get currentPage => currentPageIndex + 1;

  /// current page index start=0
  int currentPageIndex = 0;

  /// total page
  int totalPage = 0;

  /// show visiable preload page count
  int showVisiblePagesPreloadCount = 2;

  /// pdf render page item box fit
  BoxFit pdfRenderPageItemBoxFit = .fitHeight;

  /// show right scrollbar
  PdfScrollbarConfig scrollbarConfig = .right(5);
}

class PageState {
  /// y positon
  double scrollOffset = 0;

  /// x position
  double xPosition = 0;

  /// all pdf pages
  List<PageSize> pageSizes = [];

  /// active pages
  List<PagePos> allPages = [];

  /// visiable pages
  List<PagePos> visiablePages = [];
}

/// ui page
class PagePos {
  final int index;
  final double width;
  final double height;
  final double offsetY;
  final double offsetX;

  const PagePos({
    required this.index,
    required this.width,
    required this.height,
    required this.offsetY,
    required this.offsetX,
  });

  PagePos copyWith({
    int? index,
    double? width,
    double? height,
    double? offsetY,
    double? offsetX,
  }) {
    return PagePos(
      index: index ?? this.index,
      width: width ?? this.width,
      height: height ?? this.height,
      offsetY: offsetY ?? this.offsetY,
      offsetX: offsetX ?? this.offsetX,
    );
  }

  @override
  String toString() {
    return '''PagePos(index: $index, width: $width, height: $height, offsetY: $offsetY, offsetX: $offsetX)''';
  }
}

class PagePosition {
  final double offsetX;
  final double offsetY;
  final double zoom;

  const new({required this.offsetX, required this.offsetY, required this.zoom});

  Map<String, dynamic> toJson() {
    return {'offsetX': offsetX, 'offsetY': offsetY, 'zoom': zoom};
  }

  factory PagePosition.fromJson(Map<String, dynamic> json) {
    return PagePosition(
      offsetX: json['offsetX'],
      offsetY: json['offsetY'],
      zoom: json['zoom'],
    );
  }
}

extension PagePosX on PagePos {
  /// to page size
  PageSize get toPageSize =>
      .new(pageIndex: index, width: width, height: height);
}
