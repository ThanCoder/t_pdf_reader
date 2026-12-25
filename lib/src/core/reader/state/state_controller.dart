part of '../t_pdf_reader.dart';

class StateController {
  new({required this.controller, required this._imageWorker}) {
    _onEvent();
  }
  final TPdfController controller;
  final IPdfImageWorker _imageWorker;

  final _scrollController = ScrollController();

  final PdfReaderState state = .new();
  final _con = StreamController<PdfControllerEvent>.broadcast();
  Stream<PdfControllerEvent> get events => _con.stream;
  final lowImageCache = PdfPageCache();
  final highImageCache = PdfPageCache();
  StreamSubscription? _eventSub;

  void addEvent(PdfControllerEvent ev) {
    _con.add(ev);
  }

  Future<void> _init(PdfSource source) async {
    state.isError = false;
    state.isLoading = true;

    _con.add(.loading());
    final res = await _imageWorker.init(source);
    if (res.isError) {
      state.isLoading = false;
      state.err = res.msg!;
      state.isError = true;
      _con.add(.error(state.err));
      return;
    }

    state.originalPages = res.pages!;
    state.pages = state.originalPages;
    state.isLoading = false;
    _con.add(.stateLoaded());
    _con.add(.initalized());
    _updatePageSizes();
  }

  Future<void> dispose() async {
    // controller.
    _scrollController.dispose();
    _imageWorker.close();
    lowImageCache.clearAll();
    highImageCache.clearAll();
  }

  void _onEvent() async {
    _eventSub?.cancel();
    _eventSub = events.listen((e) {
      if (e.isScreenSizeChanged) {
        // _updatePageSizes();
        return;
      }
    });
  }

  void zoomIn({double step = 0.1}) {
    state.zoom = state.zoom + step;

    state.pages = state.originalPages.map((page) {
      return page.copyWith(
        width: page.width * state.zoom,
        height: page.height * state.zoom,
      );
    }).toList();
    addEvent(ZoomChanged(state.zoom));
    addEvent(.pageSizeChanged());
  }

  void zoomOut({double step = 0.1}) {
    state.zoom = state.zoom - step;

    state.pages = state.originalPages.map((page) {
      return page.copyWith(
        width: page.width * state.zoom,
        height: page.height * state.zoom,
      );
    }).toList();
    addEvent(ZoomChanged(state.zoom));
    addEvent(.pageSizeChanged());
  }

  void _updatePageSizes() {
    if (state.originalPages.isEmpty) return;

    final screenWidth = state.screenWidth;

    final scale = screenWidth / state.originalPages.first.width;

    final finalScale = scale * state.zoom;

    state.pages = state.originalPages.map((page) {
      return page.copyWith(
        width: page.width * finalScale,
        height: page.height * finalScale,
      );
    }).toList();

    addEvent(.pageSizeChanged());
  }

  final _imageQueue = PdfImageQueue(maxConcurrent: 1);

  ImageRequest requestImage(
    PageSize page,
    ImageQuality quality, {
    int priority = 0,
  }) {
    // Separate cache
    final cache = switch (quality) {
      .low => lowImageCache,
      .high => highImageCache,
    };

    final cached = cache.getCacheOrNull(page);

    if (cached != null) {
      return ImageRequest(future: Future.value(cached), release: () {});
    }

    final key = (page.pageIndex, quality);

    return _imageQueue.request(
      key: key,
      priority: priority,
      loader: () async {
        final bytes = switch (quality) {
          .low => await _imageWorker.getLowImage(page),
          .high => await _imageWorker.getHighImage(page),
        };

        if (bytes == null) return null;

        final image = PageImage(
          data: bytes,
          quality: quality,
          width: page.width,
          height: page.height,
        );

        cache.add(page, image);

        return image;
      },
    );
  }
}
