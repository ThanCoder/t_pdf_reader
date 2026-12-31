part of 'i_stream.dart';

///  empty
class EmptyStream extends IStream {
  /// new
  const new();
  @override
  Stream<Error> get error => const Stream.empty();

  @override
  Stream<Initalized> get initalized => const Stream.empty();

  @override
  Stream<Loading> get loading => const Stream.empty();

  @override
  Stream<PageSizeChanged> get pageSizeChanged => const Stream.empty();

  @override
  Stream<ScreenSizeChanged> get screenSizeChanged => const Stream.empty();

  @override
  Stream<StateLoaded> get stateLoaded => const Stream.empty();

  @override
  Stream<ZoomChanged> get zoomChanged => const Stream.empty();

  @override
  Stream<PageChanged> get pageChanged => const Stream.empty();

  @override
  Stream<VisiablePagePreloadCountChanged> get visiablePagePreloadCountChanged =>
      const Stream.empty();

  @override
  Stream<PdfScrollbarConfigChanged> get pdfScrollbarConfigChanged =>
      const Stream.empty();
}
