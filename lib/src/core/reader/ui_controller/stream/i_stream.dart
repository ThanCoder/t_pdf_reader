import 'package:t_pdf_reader/t_pdf_reader.dart';

part 'empty_stream.dart';
part 'ui_stream.dart';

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
