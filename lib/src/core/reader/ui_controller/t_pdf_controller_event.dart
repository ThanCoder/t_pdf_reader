part of '../t_pdf_reader.dart';

sealed class TPdfControllerEvent {
  const new();

  bool get isAttached => this is Attached;
  bool get isDetached => this is Detached;

  factory TPdfControllerEvent.fitZoom() => const FitZoom();
  factory TPdfControllerEvent.jumpPage(int page) => JumpPage(page);
  factory TPdfControllerEvent.setPagePosition(PagePosition position) =>
      SetPagePosition(position);
  factory TPdfControllerEvent.setOffset(double dx) => SetOffset(dx);
  factory TPdfControllerEvent.zoomIn() => const ZoomIn();
  factory TPdfControllerEvent.zoomOut() => const ZoomOut();
  factory TPdfControllerEvent.setZoom(double zoom) => SetZoom(zoom);
}

extension TPdfControllerEvX on Stream<TPdfControllerEvent> {
  Stream<T> whereType<T extends TPdfControllerEvent>() =>
      where((e) => e is T).cast<T>();

  Stream<Attached> get attached => whereType<Attached>();
  Stream<Detached> get detached => whereType<Detached>();
}

class FitZoom extends TPdfControllerEvent {
  const new();
}

class JumpPage extends TPdfControllerEvent {
  final int page;
  const new(this.page);
}

class SetPagePosition extends TPdfControllerEvent {
  final PagePosition position;
  const new(this.position);
}

class SetOffset extends TPdfControllerEvent {
  final double dx;
  const new(this.dx);
}

class ZoomIn extends TPdfControllerEvent {
  final double step;
  const new({this.step = 0.1});
}

class ZoomOut extends TPdfControllerEvent {
  final double step;
  const new({this.step = 0.1});
}

class SetZoom extends TPdfControllerEvent {
  final double zoom;
  const new(this.zoom);
}

class Attached extends TPdfControllerEvent {
  const new();
}

class Detached extends TPdfControllerEvent {
  const new();
}

class SetPdfScrollbarConfig extends TPdfControllerEvent {
  final PdfScrollbarConfig config;
  const new(this.config);
}
