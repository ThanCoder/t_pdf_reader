import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/reader/scrollbar/pdf_scrollbar_config.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

sealed class IState {
  const new();

  /// reader loading
  bool get isLoading;

  /// reader error
  bool get isError;

  /// reader error message
  String get error;

  /// scroll bar drag
  bool get scrollDragging;

  /// zoom or scale
  double get zoom;

  /// max screen height
  double get screenHeight;

  /// max screen width
  double get screenWidth;

  /// current page
  int get currentPage;

  /// total page
  int get totalPage;

  /// show visiable preload page count
  int get showVisiblePagesPreloadCount;

  /// pdf render page item box fit
  BoxFit get pdfRenderPageItemBoxFit;

  /// show right scrollbar
  PdfScrollbarConfig get scrollbarConfig;

  factory IState.empty() => const EmptyState();
  factory IState.uiState(StateController controller) => UiState(controller);
}

class UiState extends IState {
  final StateController _controller;
  const new(this._controller);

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

class EmptyState extends IState {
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
  // TODO: implement showVisiblePagesPreloadCount
  int get showVisiblePagesPreloadCount => throw UnimplementedError();

  @override
  // TODO: implement error
  String get error => throw UnimplementedError();

  @override
  // TODO: implement isError
  bool get isError => throw UnimplementedError();

  @override
  // TODO: implement isLoading
  bool get isLoading => throw UnimplementedError();

  @override
  // TODO: implement pdfRenderPageItemBoxFit
  BoxFit get pdfRenderPageItemBoxFit => throw UnimplementedError();

  @override
  // TODO: implement scrollDragging
  bool get scrollDragging => throw UnimplementedError();

  @override
  // TODO: implement scrollbarConfig
  PdfScrollbarConfig get scrollbarConfig => throw UnimplementedError();
}
