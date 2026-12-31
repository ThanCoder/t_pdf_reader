import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/reader/scrollbar/pdf_scrollbar_config.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

part 'empty_state.dart';
part 'ui_state.dart';

/// interface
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

  /// show cached pages count
  int get visiableCachedPagesCount;

  /// scroll y or scroll offset
  double get scrollOffset;

  /// scroll x
  double get offsetX;

  /// reader scrollbar enable
  bool get scrollbarEnable;

  /// render page image
  PageRenderImageType get renderImageType;

  factory IState.empty() => const EmptyState();
  factory IState.uiState(StateController controller) => UiState(controller);
}
