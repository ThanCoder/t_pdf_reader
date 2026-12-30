import 'package:t_pdf_reader/t_pdf_reader.dart';

part 'empty_stream.dart';

/// interface
sealed class IStream {
  const new();

  /// reader loaded
  Stream<Initalized> get initalized;

  /// reader state loaded
  Stream<StateLoaded> get stateLoaded;

  /// reader pdf load error
  Stream<Error> get error;

  /// reader loading
  Stream<Loading> get loading;

  /// page size changed
  Stream<PageSizeChanged> get pageSizeChanged;

  /// zoom changed
  Stream<ZoomChanged> get zoomChanged;

  /// screen size changed
  Stream<ScreenSizeChanged> get screenSizeChanged;

  /// page index changed
  Stream<PageChanged> get pageChanged;

  /// page reload count changed
  Stream<VisiablePagePreloadCountChanged> get visiablePagePreloadCountChanged;

  /// scrollbar config changed
  Stream<PdfScrollbarConfigChanged> get pdfScrollbarConfigChanged;

  factory IStream.empty() => const EmptyStream();
  factory IStream.uiStream(StateController controller) => UiStream(controller);
}

/// ui stream
class UiStream extends IStream {
  final StateController _controller;

  /// new
  const new(this._controller);

  @override
  Stream<PdfScrollbarConfigChanged> get pdfScrollbarConfigChanged =>
      _controller.events.whereType<PdfScrollbarConfigChanged>();

  @override
  Stream<VisiablePagePreloadCountChanged> get visiablePagePreloadCountChanged =>
      _controller.events.whereType<VisiablePagePreloadCountChanged>();

  @override
  Stream<PageChanged> get pageChanged =>
      _controller.events.whereType<PageChanged>();

  @override
  Stream<Error> get error => _controller.events.error;

  @override
  Stream<Initalized> get initalized => _controller.events.initalized;

  @override
  Stream<Loading> get loading => _controller.events.loading;

  @override
  Stream<PageSizeChanged> get pageSizeChanged =>
      _controller.events.pageSizeChanged;

  @override
  Stream<ScreenSizeChanged> get screenSizeChanged =>
      _controller.events.screenSizeChanged;

  @override
  Stream<StateLoaded> get stateLoaded => _controller.events.stateLoaded;

  @override
  Stream<ZoomChanged> get zoomChanged => _controller.events.zoomChanged;
}
