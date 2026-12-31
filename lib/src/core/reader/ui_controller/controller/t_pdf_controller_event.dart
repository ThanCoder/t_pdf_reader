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
  factory TPdfControllerEvent.scrollbarEnable(bool enable) =>
      SetScrollbarConfig(enable ? .left(5) : .disable());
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

/// ui SetZoomMinMax
class SetZoomMinMax extends TPdfControllerEvent {
  /// max zoom
  ///
  /// def = 5
  final double maxZoom;

  /// min zoom
  ///
  /// def=0.3
  final double minZoom;

  /// ui SetPageScrollStep
  const new({required this.maxZoom, required this.minZoom});
}

/// ui SetPageScrollStep
class SetPageScrollStep extends TPdfControllerEvent {
  /// page scroll step
  ///
  /// default=60
  final double scrollStep;

  /// ui SetPageScrollStep
  const new(this.scrollStep);
}

/// ui set render image type
class SetPageRenderImageType extends TPdfControllerEvent {
  /// render image type
  final PageRenderImageType renderImageType;

  /// ui set render image type
  const new(this.renderImageType);
}

/// ui set scrollbar config
class SetScrollbarConfig extends TPdfControllerEvent {
  /// config
  final PdfScrollbarConfig config;

  /// ui set scrollbar config
  const new(this.config);
}

/// ui fit zoom
class FitZoom extends TPdfControllerEvent {
  /// ui fit zoom
  const new();
}

/// ui jump page
class JumpPage extends TPdfControllerEvent {
  /// page
  final int page;

  /// ui jump page
  const new(this.page);
}

/// ui set page pos
class SetPagePosition extends TPdfControllerEvent {
  /// pos
  final PagePosition position;

  /// ui set page pos
  const new(this.position);
}

/// ui set offset x
class SetOffsetX extends TPdfControllerEvent {
  /// x
  final double dx;

  /// ui set offset x
  const new(this.dx);
}

/// ui zoom in
class ZoomIn extends TPdfControllerEvent {
  /// zoom + step
  final double step;

  /// ui zoom in
  const new({this.step = 0.1});
}

/// ui zoom out
class ZoomOut extends TPdfControllerEvent {
  /// zoom - step
  final double step;

  /// ui zoom out
  const new({this.step = 0.1});
}

/// ui set zoom
class SetZoom extends TPdfControllerEvent {
  /// zoom level
  final double zoom;

  /// ui set zoom
  const new(this.zoom);
}

/// reader ui event
class Attached extends TPdfControllerEvent {
  /// reader ui event
  const new();
}

/// reader ui event
class Detached extends TPdfControllerEvent {
  /// reader ui event
  const new();
}
