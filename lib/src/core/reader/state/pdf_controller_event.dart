part of '../t_pdf_reader.dart';

/// state events
sealed class PdfControllerEvent {
  const new();

  bool get hasScrollbarDragStart => this is ScrollbarDragStart;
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
  bool get isPageSizeChanged => this is PageSizeChanged;
  bool get isZoomChanged => this is ZoomChanged;
  bool get isVisiablePageChanged => this is VisiablePageChanged;
  bool get isPageScrollChanged => this is PageScrollChanged;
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

extension PdfControllerEventX on Stream<PdfControllerEvent> {
  Stream<Initalized> get initalized => whereType<Initalized>();
  Stream<StateLoaded> get stateLoaded => whereType<StateLoaded>();
  Stream<Error> get error => whereType<Error>();
  Stream<Loading> get loading => whereType<Loading>();
  Stream<PageSizeChanged> get pageSizeChanged => whereType<PageSizeChanged>();
  Stream<ZoomChanged> get zoomChanged => whereType<ZoomChanged>();
  Stream<VisiablePageChanged> get visiablePageChanged =>
      whereType<VisiablePageChanged>();
  Stream<PageScrollChanged> get pageScrollChanged =>
      whereType<PageScrollChanged>();
  Stream<PdfScrollbarConfigChanged> get pdfScrollbarConfigChanged =>
      whereType<PdfScrollbarConfigChanged>();

  /// mobile,desktop screen changed
  Stream<ScreenSizeChanged> get screenSizeChanged =>
      whereType<ScreenSizeChanged>();

  Stream<T> whereType<T extends PdfControllerEvent>() =>
      where((e) => e is T).cast<T>();
}

class PdfScrollbarConfigChanged extends PdfControllerEvent {
  const new();
}

class VisiablePagePreloadCountChanged extends PdfControllerEvent {
  const new();
}

class PageChanged extends PdfControllerEvent {
  final int page;
  const new(this.page);
}

class VisiablePageChanged extends PdfControllerEvent {
  const new();
}

class PageScrollChanged extends PdfControllerEvent {
  const new();
}

class ZoomChanged extends PdfControllerEvent {
  final double zoom;
  const new(this.zoom);
}

class ScreenSizeChanged extends PdfControllerEvent {
  const new();
}

class PageSizeChanged extends PdfControllerEvent {
  const new();
}

class StateLoaded extends PdfControllerEvent {
  const new();
}

class Loading extends PdfControllerEvent {
  const new();
}

class Initalized extends PdfControllerEvent {
  const new();
}

class Error extends PdfControllerEvent {
  final String msg;
  const new(this.msg);
}

class ScrollbarDragStart extends PdfControllerEvent {
  const new();
}

class ScrollbarDragEnd extends PdfControllerEvent {
  const new();
}
