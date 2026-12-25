// ignore_for_file: public_member_api_docs
import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/reader/cache/page_image_cache.dart';
import 'package:t_pdf_reader/src/reader/controllers/reader_state.dart';
import 'package:t_pdf_reader/src/reader/page_image_worker/i_page_image_worker.dart';
import 'package:t_pdf_reader/src/reader/controllers/reader_state_controller.dart';
import 'package:t_pdf_reader/src/reader/controllers/types/page_offset.dart';
import 'package:t_pdf_reader/src/reader/t_pdf_reader.dart';
import 'package:than_pdf_engine/core/low_level_api/pdf_document.dart';

class ReaderListItem extends StatefulWidget {
  const new({
    super.key,
    required this.offset,
    required this.stateController,
    required this.worker,
    required this.controller,
  });
  final PageOffset offset;
  final ReaderStateController stateController;
  final IPageImageWorker worker;
  final TPdfController controller;

  @override
  State<ReaderListItem> createState() => _ReaderListItemState();
}

class _ReaderListItemState extends State<ReaderListItem> {
  StreamSubscription? _subscription;
  StreamSubscription? _visiblePageSub;

  ReaderState get state => widget.stateController.state;
  int get pageIndex => widget.offset.pageIndex;
  int get pageImageLowQuality => state.pageImageLowQuality;
  double get width => widget.offset.width;
  double get height => widget.offset.height;
  PageRenderImageType get imageType =>
      widget.stateController.state.renderImageType;
  PageImageCache get lowImageCache => widget.stateController.pageImageCache;
  PageImageCache get highImageCache => widget.stateController.highImageCache;
  // builder
  late final pageImageLoadingBuilder =
      widget.controller.widgetBuilder.pageImageLoadingBuilder;
  late final placeholderBuilder =
      widget.controller.widgetBuilder.placeholderBuilder;
  late final footerBuilder = widget.controller.widgetBuilder.footerBuilder;

  int _lowRequestId = 0;
  int _highRequestId = 0;

  double? _lastWidth;
  double? _lastHeight;

  final _lowQualityDelay = Duration(milliseconds: 150);
  final _highQualityDelay = Duration(milliseconds: 100);
  Timer? _lowQualityTimer;
  Timer? _highQualityTimer;

  Uint8List? get _lowQualityImage => lowImageCache.get(pageIndex);
  set _lowQualityImage(Uint8List bytes) {
    lowImageCache.put(
      pageIndex,
      bytes,
      width: width,
      height: height,
      quality: pageImageLowQuality,
    );
  }

  Uint8List? get _lowQualityImageWH =>
      lowImageCache.getWH(pageIndex, width: width, height: height);

  Uint8List? get _highQualityImage =>
      highImageCache.getWH(pageIndex, width: width, height: height);
  // setter
  set _highQualityImage(Uint8List? bytes) {
    if (bytes == null) {
      highImageCache.remove(pageIndex);
      return;
    }
    highImageCache.put(
      pageIndex,
      bytes,
      width: width,
      height: height,
      quality: 100,
    );
  }

  bool get _hasLowImage => _lowQualityImage != null;

  @override
  void initState() {
    super.initState();

    // --------------------------------
    // Visible page event
    // --------------------------------

    _visiblePageSub = widget.stateController.stream
        .whereType<UpdateVisiblePages>()
        .listen((_) => _checkVisible());

    // --------------------------------
    // State events
    // --------------------------------

    _subscription = widget.stateController.stream.listen(_onStateEvent);

    // --------------------------------
    // Initial LOW
    // --------------------------------
    if (state.scrollbarDragging) return;
    _loadLowQuality();
  }

  @override
  void dispose() {
    _lowQualityTimer?.cancel();
    _highQualityTimer?.cancel();

    _lowRequestId++;
    _highRequestId++;
    _highQualityImage = null;

    _subscription?.cancel();
    _visiblePageSub?.cancel();

    super.dispose();
  }

  Future<Uint8List?> get _getLowImageFromWorker async {
    final res = await widget.worker.getImageLowQuality(
      pageIndex,
      quality: pageImageLowQuality,
      targetHeight: height.toInt(),
      targetWidth: width.toInt(),
      renderImageType: imageType,
    );
    if (res.isOk) {
      return res.unwrap();
    }
    return null;
  }

  Future<Uint8List?> get _getHighImageFromWorker async {
    final res = await widget.worker.getImageHighQuality(
      pageIndex,
      targetHeight: height.toInt(),
      targetWidth: width.toInt(),
      renderImageType: imageType,
    );
    if (res.isOk) {
      return res.unwrap();
    }
    return null;
  }

  // ============================================================
  // Visible Page
  // ============================================================

  void _checkVisible() {
    if (!mounted) return;

    final visiblePages = widget.stateController.state.visiablePages;

    if (!visiblePages.contains(pageIndex)) {
      // Visible မဟုတ်တော့ရင် pending HIGH ကို cancel
      // လုပ်ထားတာက ပိုကောင်းတယ်။
      _highQualityTimer?.cancel();

      return;
    }

    // LOW ရပြီးမှ HIGH schedule လုပ်မယ်။

    if (_hasLowImage) {
      _scheduleHighQuality();
    }
  }

  // ============================================================
  // State Event
  // ============================================================

  void _onStateEvent(ReaderEvent e) {
    if (e is UpdateVisiblePages) return;
    if (e is ScrollbarDragEvent) {
      if (!e.dragEnd) {
        return;
      }
    }
    // print('[ReaderSingleThreadItem]: $e');
    // --------------------------------
    // Zoom / Mobile Scale
    // --------------------------------

    if (e.zoomAndScaledChanged) {
      _highQualityImage = null;
      _scheduleLowQuality();
      return;
    }

    // --------------------------------
    // User Jump
    // --------------------------------

    if (e is UserJumpChanged ||
        e is MobileScrollEnd ||
        e is ScrollbarDragEvent) {
      _scheduleLowQuality();
      return;
    }
  }

  void _scheduleLowQuality() {
    if (!mounted) return;

    // User က ဆက် zoom / scale / jump လုပ်နေသရွေ့
    // timer ကို reset လုပ်မယ်။
    _lowQualityTimer?.cancel();

    // HIGH pending ဖြစ်နေရင်လည်း cancel။
    //
    // လက်ရှိ layout မတည်ငြိမ်သေးတဲ့အတွက်
    // HQ ကို မစသင့်သေးဘူး။
    _highQualityTimer?.cancel();

    _lowQualityTimer = Timer(_lowQualityDelay, _loadLowQuality);
  }

  void _scheduleHighQuality() {
    if (!mounted) return;
    if (!_hasLowImage) return;
    if (_highQualityImage != null) return;

    final visiblePages = widget.stateController.state.visiablePages;

    if (!visiblePages.contains(widget.offset.pageIndex)) return;

    _highQualityTimer?.cancel();

    _highQualityTimer = Timer(_highQualityDelay, _loadHighQuality);
  }

  Future<void> _loadLowQuality() async {
    if (!mounted) return;
    // --------------------------------
    // Same size
    // --------------------------------

    if (_lastWidth == width && _lastHeight == height) {
      if (_hasLowImage) {
        _scheduleHighQuality();
      }

      return;
    }

    final requestId = ++_lowRequestId;

    // Cache
    final cached = _lowQualityImage;
    // cache ရှိရင်
    if (cached != null) {
      if (!mounted || requestId != _lowRequestId) {
        return;
      }

      _lastWidth = width;
      _lastHeight = height;

      _scheduleHighQuality();

      return;
    }
    // မရှိရင်
    final bytes = await _getLowImageFromWorker;

    if (!mounted || requestId != _lowRequestId) {
      return;
    }
    if (bytes == null) {
      debugPrint('Page Index: $pageIndex - [_getLowImageFromWorker] error');
      return;
    }

    // set cache
    _lowQualityImage = bytes;

    _lastWidth = width;
    _lastHeight = height;
    setState(() {});

    _scheduleHighQuality();
  }

  Future<void> _loadHighQuality() async {
    if (!mounted) return;

    // LOW မပြီးသေးရင် မလုပ်ပါနဲ့။
    if (!_hasLowImage) return;

    // HIGH ရှိပြီးသား
    if (_highQualityImage != null) return;

    // လက်ရှိ page က REAL visible ဖြစ်သေးလား
    final visiblePages = widget.stateController.state.visiablePages;

    if (!visiblePages.contains(widget.offset.pageIndex)) {
      return;
    }

    final requestId = ++_highRequestId;

    // --------------------------------
    // Render HIGH
    // --------------------------------
    // print('[fetch high]: W:${widget.offset.width}-H:${widget.offset.height}');
    final bytes = await _getHighImageFromWorker;

    if (!mounted || requestId != _highRequestId) {
      return;
    }
    if (bytes == null) {
      debugPrint('Page Index: $pageIndex - [_getHighImageFromWorker] error');
      return;
    }

    // --------------------------------
    // HIGH = memory only
    // --------------------------------

    _highQualityImage = bytes;

    setState(() {});

    _lowFeedbackImage();
  }

  Future<void> _lowFeedbackImage() async {
    final img = _lowQualityImageWH;
    // ရှိနေရင် မထည့်တော့ဘူး
    if (img != null) return;

    final requestId = ++_lowRequestId;

    final bytes = await _getLowImageFromWorker;

    if (!mounted || requestId != _lowRequestId) {
      return;
    }
    if (bytes == null) {
      debugPrint(
        '[_lowFeedbackImage]: Page Index: $pageIndex - [_getLowImageFromWorker] error',
      );
      return;
    }
    _lowQualityImage = bytes;
  }

  @override
  Widget build(BuildContext context) {
    final content = Column(
      children: [
        Expanded(child: _image),
        if (footerBuilder != null) footerBuilder!(context, widget.offset),
      ],
    );

    if (state.pageItemDebugMode) {
      return Stack(
        children: [
          content,
          if (_highQualityImage != null)
            Positioned(
              child: Text(
                'High Quality',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: .bold,
                  color: Colors.green,
                ),
              ),
            ),
        ],
      );
    }
    return content;
  }

  Widget get _image {
    final bytes = _highQualityImage ?? _lowQualityImage;

    if (bytes != null) {
      return SizedBox.expand(
        child: Image.memory(
          bytes,
          fit: .fill,
          gaplessPlayback: true,
          width: width,
          // height: height,
        ),
      );
    }

    if (pageImageLoadingBuilder != null) {
      return Center(child: pageImageLoadingBuilder!(context, widget.offset));
    }
    if (placeholderBuilder != null) {
      return Center(child: placeholderBuilder!(context));
    }
    final iconSize = min(widget.offset.width, widget.offset.height) * 0.4;
    return Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(border: .all()),
        child: Icon(Icons.image_not_supported_outlined, size: iconSize),
      ),
    );
  }
}
