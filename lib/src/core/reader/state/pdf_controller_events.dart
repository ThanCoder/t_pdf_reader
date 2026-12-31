part of '../t_pdf_reader.dart';

/// core event
class ZoomMinMaxChanged extends PdfControllerEvent {
  /// core event
  const new();
}

/// core event
class PageScrollStepChanged extends PdfControllerEvent {
  /// core event
  const new();
}

/// core event
class PageRenderImageTypeChanged extends PdfControllerEvent {
  /// core event
  const new();
}

/// pdf core event
class PdfScrollbarConfigChanged extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class VisiablePagePreloadCountChanged extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class PageChanged extends PdfControllerEvent {
  /// page
  final int page;

  /// pdf core  event
  const new(this.page);
}

/// pdf core  event
class VisiablePageChanged extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class PageScrollChanged extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class ZoomChanged extends PdfControllerEvent {
  /// zoom value
  final double zoom;

  ///new
  const new(this.zoom);
}

/// pdf core  event
class ScreenSizeChanged extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class PageSizeChanged extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class StateLoaded extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class Loading extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class Initalized extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class Error extends PdfControllerEvent {
  /// error msg
  final String msg;

  /// pdf core  event
  const new(this.msg);
}

/// pdf core  event
class ScrollbarDragStart extends PdfControllerEvent {
  /// pdf core  event
  const new();
}

/// pdf core  event
class ScrollbarDragEnd extends PdfControllerEvent {
  /// pdf core  event
  const new();
}
