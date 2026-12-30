part of '../t_pdf_reader.dart';

/// state events
sealed class PdfControllerEvent {
  /// new
  const new();

  /// scroll drag start
  bool get hasScrollbarDragStart => this is ScrollbarDragStart;

  /// scroll drag end
  bool get hasScrollbarDragEnd => this is ScrollbarDragEnd;

  /// reader loaded successfully
  bool get hasInitalized => this is Initalized;

  /// reader has error
  bool get hasError => this is Error;

  /// controller state loaded
  bool get hasStateLoaded => this is StateLoaded;

  /// reader loading
  bool get isLoading => this is Loading;

  /// mobile,desktop screen changed
  bool get isScreenSizeChanged => this is ScreenSizeChanged;

  /// page size changed
  bool get isPageSizeChanged => this is PageSizeChanged;

  /// zoom changed or zoomIn,zoomOut,setZoom
  bool get isZoomChanged => this is ZoomChanged;

  /// rebuild page
  bool get isVisiablePageChanged => this is VisiablePageChanged;

  /// page scroll changed
  bool get isPageScrollChanged => this is PageScrollChanged;

  /// pdf scrollbar config
  bool get isPdfScrollbarConfigChanged => this is PdfScrollbarConfigChanged;

  factory PdfControllerEvent.loading() => const Loading();
  factory PdfControllerEvent.initalized() => const Initalized();
  factory PdfControllerEvent.stateLoaded() => const StateLoaded();
  factory PdfControllerEvent.error(String msg) => Error(msg);
  factory PdfControllerEvent.scrollbarDragStart() => const ScrollbarDragStart();
  factory PdfControllerEvent.scrollbarDragEnd() => const ScrollbarDragEnd();
  factory PdfControllerEvent.pageSizeChanged() => const PageSizeChanged();

  /// mobile,desktop screen changed
  factory PdfControllerEvent.screenSizeChanged() => const ScreenSizeChanged();
  factory PdfControllerEvent.visiablePageChanged() =>
      const VisiablePageChanged();
  factory PdfControllerEvent.pageScrollChanged() => const PageScrollChanged();
}

/// event x
extension PdfControllerEventX on Stream<PdfControllerEvent> {
  /// reader loaded
  Stream<Initalized> get initalized => whereType<Initalized>();

  /// reader state loaded
  Stream<StateLoaded> get stateLoaded => whereType<StateLoaded>();

  /// reader load pdf error
  Stream<Error> get error => whereType<Error>();

  /// reader pdf loading
  Stream<Loading> get loading => whereType<Loading>();

  /// page size changed
  Stream<PageSizeChanged> get pageSizeChanged => whereType<PageSizeChanged>();

  /// reader zoom changed
  Stream<ZoomChanged> get zoomChanged => whereType<ZoomChanged>();

  /// rebuild page layout
  Stream<VisiablePageChanged> get visiablePageChanged =>
      whereType<VisiablePageChanged>();

  /// page scroll changed
  Stream<PageScrollChanged> get pageScrollChanged =>
      whereType<PageScrollChanged>();

  /// scrollbar config changed
  Stream<PdfScrollbarConfigChanged> get pdfScrollbarConfigChanged =>
      whereType<PdfScrollbarConfigChanged>();

  /// mobile,desktop screen changed
  Stream<ScreenSizeChanged> get screenSizeChanged =>
      whereType<ScreenSizeChanged>();

  /// event T
  Stream<T> whereType<T extends PdfControllerEvent>() =>
      where((e) => e is T).cast<T>();
}
