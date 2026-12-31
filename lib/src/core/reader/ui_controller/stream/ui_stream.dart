part of 'i_stream.dart';

/// ui stream
class UiStream extends IStream {
  final StateController _controller;

  /// new
  const new(this._controller);

  Stream<PdfControllerEvent> get _all => _controller.events;

  @override
  Stream<PdfScrollbarConfigChanged> get pdfScrollbarConfigChanged =>
      _all.whereType<PdfScrollbarConfigChanged>();

  @override
  Stream<VisiablePagePreloadCountChanged> get visiablePagePreloadCountChanged =>
      _all.whereType<VisiablePagePreloadCountChanged>();

  @override
  Stream<PageChanged> get pageChanged => _all.whereType<PageChanged>();

  @override
  Stream<Error> get error => _all.error;

  @override
  Stream<Initalized> get initalized => _all.initalized;

  @override
  Stream<Loading> get loading => _all.loading;

  @override
  Stream<PageSizeChanged> get pageSizeChanged => _all.pageSizeChanged;

  @override
  Stream<ScreenSizeChanged> get screenSizeChanged => _all.screenSizeChanged;

  @override
  Stream<StateLoaded> get stateLoaded => _all.stateLoaded;

  @override
  Stream<ZoomChanged> get zoomChanged => _all.zoomChanged;
}
