part of '../t_pdf_reader.dart';

/// core state controller
class StateController {
  ///new
  new({required this.controller, required this._imageWorker}) {
    _onEvent();
  }

  /// ui controller
  final TPdfController controller;
  final IPdfImageWorker _imageWorker;

  /// core state
  final PdfReaderState state = .new();
  final _con = StreamController<PdfControllerEvent>.broadcast();

  /// core event
  Stream<PdfControllerEvent> get events => _con.stream;

  /// pdf item low cache
  final lowImageCache = PdfPageCache();

  /// pdf item high cache
  final highImageCache = PdfPageCache();
  StreamSubscription? _eventSub;
  StreamSubscription? _uiEventSub;
  late final AnimationController _scrollAnimationController;

  /// add command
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

    state.pageState.pageSizes = res.pages!;
    state.isLoading = false;
    state.totalPage = res.pages!.length;

    _con.add(.stateLoaded());
    _con.add(.initalized());
    _con.add(PageChanged(state.currentPage));
    _buildUIPages();
  }

  void _onEvent() async {
    _eventSub?.cancel();
    _eventSub = events.listen((e) {
      if (e.isScreenSizeChanged) {
        _buildUIPages();
        return;
      }
    });
    // ui controlle event
    _uiEventSub?.cancel();
    _uiEventSub = controller.event.listen((e) {
      switch (e) {
        case SetScrollbarConfig(config: final val):
          state.scrollbarConfig = val;
          addEvent(PdfScrollbarConfigChanged());
          break;
        case ZoomIn(step: final val):
          zoomIn(step: val);
          break;
        case ZoomOut(step: final val):
          zoomOut(step: val);
          break;
        case SetZoom(zoom: final val):
          setZoom(val);
          break;
        case JumpPage(page: final val):
          jumpPage(val - 1);
          break;
        case SetOffsetX(dx: final dx):
          setOffsetX(dx);
          break;
        case SetPagePosition(position: final val):
          setPagePosition(val);
          break;
        case FitZoom():
          fitZoom();
          break;
        case SetPageRenderImageType(renderImageType: final val):
          state.renderImageType = val;
          addEvent(const PageRenderImageTypeChanged());
          break;
        case SetPageScrollStep(scrollStep: final val):
          state.pageScrollStep = val;
          addEvent(const PageScrollStepChanged());
          break;
        case SetZoomMinMax(maxZoom: final maxZoom, minZoom: final minZoom):
          state.maxZoom = maxZoom;
          state.minZoom = minZoom;
          addEvent(const ZoomMinMaxChanged());
          break;
        default:
          break;
      }
    });
  }

  /// closed -> animation,worker,event,clear resources
  Future<void> dispose() async {
    // controller.
    _scrollAnimationController.dispose();
    _imageWorker.close();
    _eventSub?.cancel();
    _uiEventSub?.cancel();
    clearDocumentResources();
  }

  /// zoom in
  void zoomIn({double step = 0.1}) {
    final val = state.zoom + step;
    setZoom(val.clamp(state.minZoom, state.maxZoom));
  }

  /// zoom out
  void zoomOut({double step = 0.1}) {
    final val = state.zoom - step;
    setZoom(val);
  }

  /// set offset x
  void setOffsetX(double dx) {
    state.pageState.xPosition += dx;
    addEvent(.pageSizeChanged());
  }

  /// jump page
  void jumpPage(int pageIndex) {
    final pages = state.pageState.allPages;

    if (pages.isEmpty) return;

    final index = pages.indexWhere((page) => page.index == pageIndex);

    if (index == -1) return;

    final page = pages[index];

    final maxScroll =
        pages.last.offsetY + pages.last.height - state.screenHeight;

    state.pageState.scrollOffset = page.offsetY.clamp(
      0.0,
      maxScroll > 0 ? maxScroll : 0.0,
    );

    _updateVisiblePages();
  }

  /// page pos
  void setPagePosition(PagePosition position) {
    state.zoom = position.zoom.clamp(state.minZoom, state.maxZoom);

    state.pageState.xPosition = position.offsetX;

    _buildUIPages();

    final pages = state.pageState.allPages;

    final maxScroll = pages.isEmpty
        ? 0.0
        : pages.last.offsetY + pages.last.height - state.screenHeight;

    state.pageState.scrollOffset = position.offsetY.clamp(
      0.0,
      maxScroll > 0 ? maxScroll : 0.0,
    );

    _updateVisiblePages();

    addEvent(ZoomChanged(state.zoom));
    addEvent(.pageSizeChanged());
  }

  /// fit screen width
  void fitZoom() {
    if (state.pageState.pageSizes.isEmpty) return;

    setZoom(1.0);

    state.pageState.xPosition = 0;

    addEvent(.pageSizeChanged());
  }

  /// set zoom
  void setZoom(double zoom) {
    final newZoom = zoom.clamp(state.minZoom, state.maxZoom);

    if (state.zoom == newZoom) return;

    final pages = state.pageState.allPages;

    if (pages.isEmpty) {
      state.zoom = newZoom;
      _buildUIPages();
      return;
    }

    // 1. Old viewport center
    final oldCenter = state.pageState.scrollOffset + state.screenHeight / 2;

    // 2. Find page at center
    final anchorPage = PageLogic.getPageAtPosition(
      pages: pages,
      position: oldCenter,
    );

    // 3. Save relative position inside page
    final relativeY = anchorPage == null
        ? 0.0
        : (oldCenter - anchorPage.offsetY) / anchorPage.height;

    // 4. Rebuild with new zoom
    state.zoom = newZoom;

    addEvent(ZoomChanged(state.zoom));

    _buildUIPages();

    // 5. Restore the same relative position
    if (anchorPage != null) {
      final newPage = state.pageState.allPages.firstWhere(
        (page) => page.index == anchorPage.index,
      );

      final newCenter = newPage.offsetY + newPage.height * relativeY;

      state.pageState.scrollOffset = newCenter - state.screenHeight / 2;
    }

    // 6. Clamp offset
    final newPages = state.pageState.allPages;

    final maxScroll = newPages.isEmpty
        ? 0.0
        : newPages.last.offsetY + newPages.last.height - state.screenHeight;

    state.pageState.scrollOffset = state.pageState.scrollOffset.clamp(
      0.0,
      maxScroll > 0 ? maxScroll : 0.0,
    );

    _updateVisiblePages();

    addEvent(.pageSizeChanged());
  }

  /// scroll by mouse
  void scrollBy(double dy) {
    final oldOffset = state.pageState.scrollOffset;

    final maxScroll = state.pageState.allPages.isEmpty
        ? 0.0
        : state.pageState.allPages.last.offsetY +
              state.pageState.allPages.last.height -
              state.screenHeight;

    final newOffset = oldOffset + dy;

    state.pageState.scrollOffset = newOffset.clamp(
      0.0,
      maxScroll > 0 ? maxScroll : 0.0,
    );

    // print('DY: $dy');
    // print('Old Offset: $oldOffset');
    // print('New Offset: ${state.pageState.scrollOffset}');

    _updateVisiblePages();
    addEvent(.pageScrollChanged());
  }

  /// page scroll up
  void scrollUp() {
    scrollBy(-state.pageScrollStep);
  }

  /// page scroll down
  void scrollDown() {
    scrollBy(state.pageScrollStep);
  }

  /// page scroll down
  void pageDown() {
    scrollBy(state.screenHeight);
  }

  /// page scroll up
  void pageUp() {
    scrollBy(-state.screenHeight);
  }

  /// build visiable pages
  void _updateVisiblePages() {
    final oldCount = state.pageState.visiablePages.length;

    state.pageState.visiablePages = PageLogic.getVisiblePages(
      pages: state.pageState.allPages,
      scrollOffset: state.pageState.scrollOffset,
      viewportHeight: state.screenHeight,
      preloadCount: state.showVisiblePagesPreloadCount,
    );
    if (state.pageState.visiablePages.length != oldCount) {
      addEvent(VisiablePagePreloadCountChanged());
    }
    // final center = state.pageState.scrollOffset + state.screenHeight / 2;

    final currentIndex = PageLogic.getCurrentPage(
      pages: state.pageState.allPages,
      scrollOffset: state.pageState.scrollOffset,
      viewportHeight: state.screenHeight,
    );
    if (currentIndex != null && state.currentPageIndex != currentIndex) {
      state.currentPageIndex = currentIndex;
      addEvent(PageChanged(state.currentPage));
    }
    addEvent(.visiablePageChanged());
  }

  /// build layout
  void _buildUIPages() {
    if (state.pageState.pageSizes.isEmpty) return;

    final pageSizes = state.pageState.pageSizes;

    final fitScale = PageLogic.calculateScale(
      pageWidth: pageSizes.first.width,
      maxWidth: state.screenWidth,
    );

    final scale = fitScale * state.zoom;

    state.pageState.allPages = PageLogic.buildUiPages(
      pageSizes,
      scale: scale,
      spacing: 0,
      // spacing: state.pageState.itemSpacing,
      screenWidth: state.screenWidth,
    );

    _updateVisiblePages();
  }

  /// view update
  /// mobile screen changed
  void updateViewport({required double width, required double height}) {
    // Viewport မပြောင်းခင် အလယ်နေရာကို ရှာမယ်။
    final oldCenter = state.pageState.scrollOffset + state.screenHeight / 2;

    final oldPage = PageLogic.getPageAtPosition(
      pages: state.pageState.allPages,
      position: oldCenter,
    );

    // Page အတွင်း ဘယ်နေရာရောက်နေသလဲ။
    final relativeY = oldPage == null
        ? 0.0
        : ((oldCenter - oldPage.offsetY) / oldPage.height).clamp(0.0, 1.0);

    // Screen size အသစ်သတ်မှတ်မယ်။
    state.screenWidth = width;
    state.screenHeight = height;

    // Page တွေရဲ့ scale နဲ့ position အသစ်ပြန်တွက်မယ်။
    _buildUIPages();

    // အရင်ဖတ်နေတဲ့ Page ကို အသစ်ထဲမှာ ပြန်ရှာမယ်။
    if (oldPage != null) {
      // final newPage = PageLogic.getPageAtPosition(
      //   pages: state.pageState.allPages,
      //   position: 0, // ဒီနေရာမှာ မသုံးပါ။
      // );

      final targetPage = state.pageState.allPages
          .where((p) => p.index == oldPage.index)
          .firstOrNull;

      if (targetPage != null) {
        final newCenter = targetPage.offsetY + targetPage.height * relativeY;

        state.pageState.scrollOffset = newCenter - state.screenHeight / 2;
      }
    }

    // Scroll boundary ကို ကန့်သတ်မယ်။
    final pages = state.pageState.allPages;

    final maxScroll = pages.isEmpty
        ? 0.0
        : pages.last.offsetY + pages.last.height - state.screenHeight;

    state.pageState.scrollOffset = state.pageState.scrollOffset.clamp(
      0.0,
      maxScroll > 0 ? maxScroll : 0.0,
    );

    _updateVisiblePages();
  }

  /// *************Animate*********************

  /// initState ထဲမှာ
  ///
  /// SingleTickerProviderStateMixin ကို with လုပ်
  void initScrollAnimation(TickerProvider vsync) {
    _scrollAnimationController = AnimationController.unbounded(vsync: vsync);

    _scrollAnimationController.addListener(() {
      state.pageState.scrollOffset = _scrollAnimationController.value;

      _updateVisiblePages();
      addEvent(.pageScrollChanged());
    });
  }

  /// stop scroll animation
  void stopScrollAnimation() {
    _scrollAnimationController.stop();
  }

  /// i do't know!
  void fling(double velocity) {
    _scrollAnimationController.stop();

    final pages = state.pageState.allPages;

    if (pages.isEmpty) return;

    // final simulation = FrictionSimulation(
    //   0.135,
    //   state.pageState.scrollOffset,
    //   velocity,
    // );
    final maxScroll =
        (pages.last.offsetY + pages.last.height - state.screenHeight).clamp(
          0.0,
          double.infinity,
        );

    _scrollAnimationController.animateWith(
      // simulation,
      BoundedFrictionSimulation(
        0.135,
        state.pageState.scrollOffset,
        velocity,
        0,
        maxScroll,
      ),
    );
  }

  /// clear resources
  void clearDocumentResources() {
    // 2. Clear custom image cache
    lowImageCache.clearAll();
    highImageCache.clearAll();

    // 3. Clear page data
    state.pageState.visiablePages.clear();
    state.pageState.allPages.clear();
    state.pageState.pageSizes.clear();

    // 4. Reset offsets
    state.pageState.scrollOffset = 0;
    state.pageState.xPosition = 0;

    // 5. Clear Flutter image cache
    final cache = PaintingBinding.instance.imageCache;
    cache.clear();
    cache.clearLiveImages();

    addEvent(.visiablePageChanged());
  }

  /// *************Request Image Queue*********************
  final _imageQueue = PdfImageQueue(maxConcurrent: 1);

  /// req page image item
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
          .low => await _imageWorker.getLowImage(page, state.renderImageType),
          .high => await _imageWorker.getHighImage(page, state.renderImageType),
        };

        if (bytes == null) return null;

        final image = PageImage(
          data: bytes,
          quality: quality,
          width: page.width,
          height: page.height,
          renderImageType: state.renderImageType,
        );

        cache.add(page, image);

        return image;
      },
    );
  }
}
