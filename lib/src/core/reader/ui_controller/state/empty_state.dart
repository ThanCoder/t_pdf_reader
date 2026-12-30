part of 'i_state.dart';

/// emtpy
class EmptyState extends IState {
  /// new
  const new();
  @override
  int get currentPage => throw UnimplementedError();

  @override
  double get screenHeight => throw UnimplementedError();

  @override
  double get screenWidth => throw UnimplementedError();

  @override
  int get totalPage => throw UnimplementedError();

  @override
  double get zoom => throw UnimplementedError();

  @override
  int get showVisiblePagesPreloadCount => throw UnimplementedError();

  @override
  String get error => throw UnimplementedError();

  @override
  bool get isError => throw UnimplementedError();

  @override
  bool get isLoading => throw UnimplementedError();

  @override
  BoxFit get pdfRenderPageItemBoxFit => throw UnimplementedError();

  @override
  bool get scrollDragging => throw UnimplementedError();

  @override
  PdfScrollbarConfig get scrollbarConfig => throw UnimplementedError();

  @override
  int get visiableCachedPagesCount => throw UnimplementedError();

  @override
  double get offsetX => throw UnimplementedError();

  @override
  double get scrollOffset => throw UnimplementedError();
}
