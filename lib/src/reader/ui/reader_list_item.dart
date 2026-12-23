// ignore_for_file: public_member_api_docs
import 'dart:async';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/reader/page_image_worker/i_page_image_worker.dart';
import 'package:t_pdf_reader/src/reader/controllers/reader_state_controller.dart';
import 'package:t_pdf_reader/src/reader/controllers/types/page_offset.dart';
import 'package:t_pdf_reader/src/reader/t_pdf_reader.dart';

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

  late final state = widget.stateController.state;
  late final pageIndex = widget.offset.pageIndex;
  late final pageImageLowQuality = state.pageImageLowQuality;
  late final width = widget.offset.width;
  late final height = widget.offset.height;
  late final imageType = widget.stateController.state.renderImageType;
  late final imageCache = widget.stateController.pageImageCache;
  late final highImageCache = widget.stateController.highImageCache;
  late final pageImageLoadingBuilder =
      widget.controller.widgetBuilder.pageImageLoadingBuilder;
  late final placeholderBuilder =
      widget.controller.widgetBuilder.placeholderBuilder;
  late final footerBuilder = widget.controller.widgetBuilder.footerBuilder;

  int _lowRequestId = 0;
  int _highRequestId = 0;
  Uint8List? _highQualityImage;

  double? _lastWidth;
  double? _lastHeight;

  final _lowQualityDelay = Duration(milliseconds: 150);
  final _highQualityDelay = Duration(milliseconds: 100);
  Timer? _lowQualityTimer;
  Timer? _highQualityTimer;

  bool get _hasLowImage =>
      imageCache.exists(pageIndex, width: width, height: height);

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

  // ============================================================
  // Visible Page
  // ============================================================

  void _checkVisible() {
    if (!mounted) return;

    final visiblePages = widget.stateController.state.visiablePages;

    final pageIndex = widget.offset.pageIndex;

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
    final cached = imageCache.get(pageIndex, width: width, height: height);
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
    final image = await widget.worker.getImageLowQuality(
      pageIndex,
      quality: pageImageLowQuality,
      targetHeight: height.toInt(),
      targetWidth: width.toInt(),
      renderImageType: imageType,
    );

    if (!mounted || requestId != _lowRequestId) {
      return;
    }

    final bytes = image.unwrap();
    // set cache
    imageCache.put(
      pageIndex,
      bytes,
      width: width,
      height: height,
      quality: pageImageLowQuality,
    );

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

    final image = await widget.worker.getImageHighQuality(
      pageIndex,
      targetHeight: height.toInt(),
      targetWidth: width.toInt(),
      renderImageType: imageType,
    );

    if (!mounted || requestId != _highRequestId) {
      return;
    }

    // --------------------------------
    // HIGH = memory only
    // --------------------------------

    final bytes = image.unwrap();

    _highQualityImage = bytes;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(child: _image),
        if (footerBuilder != null) footerBuilder!(context, widget.offset),
      ],
    );
  }

  Widget get _image {
    final cached = imageCache.get(pageIndex, width: width, height: height);
    final bytes = _highQualityImage ?? cached;

    if (bytes != null) {
      return SizedBox.expand(
        child: Image.memory(
          bytes,
          fit: .fitWidth,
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
