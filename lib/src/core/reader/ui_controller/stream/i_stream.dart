import 'package:t_pdf_reader/t_pdf_reader.dart';

sealed class IStream {
  const new();

  Stream<Initalized> get initalized;
  Stream<StateLoaded> get stateLoaded;
  Stream<Error> get error;
  Stream<Loading> get loading;
  Stream<PageSizeChanged> get pageSizeChanged;
  Stream<ZoomChanged> get zoomChanged;
  Stream<VisiablePageChanged> get visiablePageChanged;
  Stream<ScreenSizeChanged> get screenSizeChanged;
  Stream<PageChanged> get pageChanged;
  Stream<VisiablePagePreloadCountChanged> get visiablePagePreloadCountChanged;

  factory IStream.empty() => const EmptyStream();
  factory IStream.uiStream(StateController controller) => UiStream(controller);
}

class UiStream extends IStream {
  final StateController _controller;
  const new(this._controller);
  
  @override
  Stream<VisiablePagePreloadCountChanged> get visiablePagePreloadCountChanged => _controller.events.whereType<VisiablePagePreloadCountChanged>();
  
  @override
  Stream<PageChanged> get pageChanged => _controller.events.whereType<PageChanged>();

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
  Stream<VisiablePageChanged> get visiablePageChanged => _controller.events.visiablePageChanged;

  @override
  Stream<ScreenSizeChanged> get screenSizeChanged =>
      _controller.events.screenSizeChanged;

  @override
  Stream<StateLoaded> get stateLoaded => _controller.events.stateLoaded;

  @override
  Stream<ZoomChanged> get zoomChanged => _controller.events.zoomChanged;
}

class EmptyStream extends IStream {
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
  Stream<VisiablePageChanged> get visiablePageChanged => throw UnimplementedError();

  @override
  Stream<ScreenSizeChanged> get screenSizeChanged => throw UnimplementedError();

  @override
  Stream<StateLoaded> get stateLoaded => throw UnimplementedError();

  @override
  Stream<ZoomChanged> get zoomChanged => throw UnimplementedError();

  @override
  // TODO: implement pageChanged
  Stream<PageChanged> get pageChanged => throw UnimplementedError();

  @override
  // TODO: implement visiablePagePreloadCountChanged
  Stream<VisiablePagePreloadCountChanged> get visiablePagePreloadCountChanged => throw UnimplementedError();
}
