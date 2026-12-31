part of 'i_state.dart';

/// ui state
class UiState extends IState {
  final StateController _controller;

  /// ui state
  const new(this._controller);

  @override
  PageRenderImageType get renderImageType => _controller.state.renderImageType;

  @override
  bool get scrollbarEnable => _controller.state.scrollbarConfig.enable;

  @override
  double get offsetX => _controller.state.pageState.xPosition;

  @override
  double get scrollOffset => _controller.state.pageState.scrollOffset;

  @override
  int get visiableCachedPagesCount =>
      _controller.state.pageState.visiablePages.length;

  @override
  int get showVisiblePagesPreloadCount =>
      _controller.state.showVisiblePagesPreloadCount;

  @override
  int get currentPage => _controller.state.currentPage;

  @override
  double get screenHeight => _controller.state.screenHeight;

  @override
  double get screenWidth => _controller.state.screenWidth;

  @override
  int get totalPage => _controller.state.totalPage;

  @override
  double get zoom => _controller.state.zoom;

  @override
  String get error => _controller.state.err;

  @override
  bool get isError => _controller.state.isError;

  @override
  bool get isLoading => _controller.state.isLoading;

  @override
  BoxFit get pdfRenderPageItemBoxFit =>
      _controller.state.pdfRenderPageItemBoxFit;

  @override
  bool get scrollDragging => _controller.state.scrollDragging;

  @override
  PdfScrollbarConfig get scrollbarConfig => _controller.state.scrollbarConfig;
}
