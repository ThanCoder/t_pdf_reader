part of 'i_state.dart';

/// emtpy
class EmptyState extends IState {
  /// new
  const new();
  @override
  int get currentPage => 0;

  @override
  double get screenHeight => 0;

  @override
  double get screenWidth => 0;

  @override
  int get totalPage => 0;

  @override
  double get zoom => 0;

  @override
  int get showVisiblePagesPreloadCount => 0;

  @override
  String get error => "";

  @override
  bool get isError => false;

  @override
  bool get isLoading => false;

  @override
  BoxFit get pdfRenderPageItemBoxFit => .fitWidth;

  @override
  bool get scrollDragging => false;

  @override
  PdfScrollbarConfig get scrollbarConfig => .disable();

  @override
  int get visiableCachedPagesCount => 0;

  @override
  double get offsetX => 0;

  @override
  double get scrollOffset => 0;

  @override
  bool get scrollbarEnable => false;

  @override
  PageRenderImageType get renderImageType => .jpg;
}
