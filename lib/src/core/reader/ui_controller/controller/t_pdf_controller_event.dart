part of '../../t_pdf_reader.dart';

/// ui event
sealed class TPdfControllerEvent {
  const new();

  /// reader attached
  bool get isAttached => this is Attached;

  /// reader detached
  bool get isDetached => this is Detached;

  factory TPdfControllerEvent.fitZoom() => const FitZoom();
  factory TPdfControllerEvent.jumpPage(int page) => JumpPage(page);
  factory TPdfControllerEvent.setPagePosition(PagePosition position) =>
      SetPagePosition(position);
  factory TPdfControllerEvent.setOffset(double dx) => SetOffsetX(dx);
  factory TPdfControllerEvent.zoomIn() => const ZoomIn();
  factory TPdfControllerEvent.zoomOut() => const ZoomOut();
  factory TPdfControllerEvent.setZoom(double zoom) => SetZoom(zoom);
  factory TPdfControllerEvent.setScrollbarConfig(
    PdfScrollbarConfig scrollbarConfig,
  ) => SetScrollbarConfig(scrollbarConfig);
}

/// event x
extension TPdfControllerEvX on Stream<TPdfControllerEvent> {
  /// event filter
  Stream<T> whereType<T extends TPdfControllerEvent>() =>
      where((e) => e is T).cast<T>();

  /// reader attached
  Stream<Attached> get attached => whereType<Attached>();

  /// reader detached
  Stream<Detached> get detached => whereType<Detached>();
}

/// ui set scrollbar config
class SetScrollbarConfig extends TPdfControllerEvent {
  /// config
  final PdfScrollbarConfig config;

  /// new
  const new(this.config);
}

/// ui fit zoom
class FitZoom extends TPdfControllerEvent {
  /// new
  const new();
}

/// ui jump page
class JumpPage extends TPdfControllerEvent {
  /// page
  final int page;

  /// new
  const new(this.page);
}

/// ui set page pos
class SetPagePosition extends TPdfControllerEvent {
  /// pos
  final PagePosition position;

  /// new
  const new(this.position);
}

/// ui set offset x
class SetOffsetX extends TPdfControllerEvent {
  /// x
  final double dx;

  /// new
  const new(this.dx);
}

/// ui zoom in
class ZoomIn extends TPdfControllerEvent {
  /// zoom + step
  final double step;

  /// new
  const new({this.step = 0.1});
}

/// ui zoom out
class ZoomOut extends TPdfControllerEvent {
  /// zoom - step
  final double step;

  /// new
  const new({this.step = 0.1});
}

/// ui set zoom
class SetZoom extends TPdfControllerEvent {
  /// zoom level
  final double zoom;

  /// new
  const new(this.zoom);
}

/// reader event
class Attached extends TPdfControllerEvent {
  /// new
  const new();
}

/// reader event
class Detached extends TPdfControllerEvent {
  /// new
  const new();
}
