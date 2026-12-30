part of 'i_stream.dart';

///  empty
class EmptyStream extends IStream {
  /// new
  const new();
  @override
  Stream<Error> get error => throw UnimplementedError();

  @override
  Stream<Initalized> get initalized => throw UnimplementedError();

  @override
  Stream<Loading> get loading => throw UnimplementedError();

  @override
  Stream<PageSizeChanged> get pageSizeChanged => throw UnimplementedError();

  @override
  Stream<ScreenSizeChanged> get screenSizeChanged => throw UnimplementedError();

  @override
  Stream<StateLoaded> get stateLoaded => throw UnimplementedError();

  @override
  Stream<ZoomChanged> get zoomChanged => throw UnimplementedError();

  @override
  Stream<PageChanged> get pageChanged => throw UnimplementedError();

  @override
  Stream<VisiablePagePreloadCountChanged> get visiablePagePreloadCountChanged =>
      throw UnimplementedError();

  @override
  Stream<PdfScrollbarConfigChanged> get pdfScrollbarConfigChanged =>
      throw UnimplementedError();
}
