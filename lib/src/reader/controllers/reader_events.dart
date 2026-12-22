// ignore_for_file: public_member_api_docs

part of 'reader_state_controller.dart';

extension ReaderStateExt on Stream<ReaderEvent> {
  Stream<T> whereType<T extends ReaderEvent>() {
    return where((e) => e is T).cast<T>();
  }
}

final class ReaderUIRebuild {
  const new();
}

sealed class ReaderEvent {
  const new();
}

class PageRenderImageTypeChanged extends ReaderEvent {
  const new();
}

class PageRenderImageQualityChanged extends ReaderEvent {
  const new();
}

class PreloadPageCountChanged extends ReaderEvent {
  const new();
}

class UpdateViewort extends ReaderEvent {
  const new();
}

class UpdateViewortHeight extends ReaderEvent {
  const new();
}

class UpdateViewortWidth extends ReaderEvent {
  const new();
}

class UpdateVisibleCachedPages extends ReaderEvent {
  const new();
}

class UpdateVisiblePages extends ReaderEvent {
  const new();
}

class UpdateOffset extends ReaderEvent {
  const new();
}

class ReaderLoaded extends ReaderEvent {
  const new();
}

class ReaderUILoaded extends ReaderEvent {
  const new();
}

class PageChanged extends ReaderEvent {
  final int page;
  const PageChanged(this.page);
}

class ZoomChanged extends ReaderEvent {
  final double zoom;
  const ZoomChanged(this.zoom);
}

class UserJumpChanged extends ReaderEvent {
  final int page;
  const UserJumpChanged(this.page);
}

class ScaleChanged extends ReaderEvent {
  const ScaleChanged();
}

class ScrollbarUiChanged extends ReaderEvent {
  const new();
}

class MobileScaleStart extends ReaderEvent {
  const new();
}

class MobileScaleEnd extends ReaderEvent {
  const new();
}

class ScrollEnd extends ReaderEvent {
  const new();
}

class MobileScaleChanged extends ReaderEvent {
  const new();
}

class ScrollbarDragEvent extends ReaderEvent {
  final bool scrollbarDragging;
  const ScrollbarDragEvent(this.scrollbarDragging);
}

class ReaderReady extends ReaderEvent {
  const new();
}
