part of '../t_pdf_reader.dart';

sealed class PdfControllerEvent {
  const new();

  bool get hasScrollbarDragStart => this is ScrollbarDragStart;
  bool get hasScrollbarDragEnd => this is ScrollbarDragEnd;
  bool get hasInitalized => this is Initalized;
  bool get hasError => this is Error;
  bool get hasStateLoaded => this is StateLoaded;
  bool get isLoading => this is Loading;
  bool get isScreenSizeChanged => this is ScreenSizeChanged;
  bool get isPageSizeChanged => this is PageSizeChanged;
  bool get isZoomChanged => this is ZoomChanged;

  factory PdfControllerEvent.loading() => const Loading();
  factory PdfControllerEvent.initalized() => const Initalized();
  factory PdfControllerEvent.stateLoaded() => const StateLoaded();
  factory PdfControllerEvent.error(String msg) => Error(msg);
  factory PdfControllerEvent.scrollbarDragStart() => const ScrollbarDragStart();
  factory PdfControllerEvent.scrollbarDragEnd() => const ScrollbarDragEnd();
  factory PdfControllerEvent.pageSizeChanged() => const PageSizeChanged();
  factory PdfControllerEvent.screenSizeChanged() => const ScreenSizeChanged();
}

extension PdfControllerEventX on Stream<PdfControllerEvent> {
  Stream<Initalized> get initalized => whereType<Initalized>();
  Stream<StateLoaded> get stateLoaded => whereType<StateLoaded>();
  Stream<Error> get error => whereType<Error>();
  Stream<Loading> get loading => whereType<Loading>();
  Stream<PageSizeChanged> get pageSizeChanged => whereType<PageSizeChanged>();
  Stream<ZoomChanged> get zoomChanged => whereType<ZoomChanged>();
  Stream<ScreenSizeChanged> get screenSizeChanged =>
      whereType<ScreenSizeChanged>();

  Stream<T> whereType<T extends PdfControllerEvent>() =>
      where((e) => e is T).cast<T>();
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
