// // ignore_for_file: public_member_api_docs

// import 'dart:async';
// import 'dart:math';
// import 'dart:typed_data';

// import 'package:material_ui/material_ui.dart';
// import 'package:t_pdf_reader/src/reader/page_image_worker/i_page_image_worker.dart';
// import 'package:t_pdf_reader/src/reader/controllers/reader_state_controller.dart';
// import 'package:t_pdf_reader/src/reader/controllers/types/page_offset.dart';
// import 'package:t_pdf_reader/src/reader/t_pdf_reader.dart';
// import 'package:t_pdf_reader/src/reader/cache/page_image_cache.dart';

// class ReaderSingleThreadItem extends StatefulWidget {
//   const new({
//     super.key,
//     required this.offset,
//     required this.stateController,
//     required this.worker,
//     required this.imageCache,
//     required this.controller,
//   });
//   final PageOffset offset;
//   final ReaderStateController stateController;
//   final IPageImageWorker worker;
//   final PageImageCache imageCache;
//   final TPdfController controller;

//   @override
//   State<ReaderSingleThreadItem> createState() => _ReaderSingleThreadItemState();
// }

// class _ReaderSingleThreadItemState extends State<ReaderSingleThreadItem> {
//   Uint8List? _lowQualityImage;
//   Uint8List? _highQualityImage;

//   StreamSubscription? _subscription;
//   StreamSubscription? _visiblePageSub;

//   Timer? _lowQualityTimer;
//   Timer? _highQualityTimer;

//   int _lowRequestId = 0;
//   int _highRequestId = 0;

//   double? _lastWidth;
//   double? _lastHeight;

//   /// User zoom / scale လုပ်နေတုန်း
//   /// ချက်ချင်း LOW render မလုပ်ဘဲ
//   /// ဒီအချိန်လောက် ငြိမ်သွားမှ render လုပ်မယ်။
//   final _lowQualityDelay = Duration(milliseconds: 150);

//   /// LOW ပြီးသွားပြီး
//   /// HIGH မစခင် စောင့်မယ့်အချိန်။
//   final _highQualityDelay = Duration(milliseconds: 100);

//   @override
//   void initState() {
//     super.initState();

//     // --------------------------------
//     // Visible page event
//     // --------------------------------

//     _visiblePageSub = widget.stateController.stream
//         .whereType<UpdateVisiblePages>()
//         .listen((_) => _checkVisible());

//     // --------------------------------
//     // State events
//     // --------------------------------

//     _subscription = widget.stateController.stream.listen(_onStateEvent);

//     // --------------------------------
//     // Initial LOW
//     // --------------------------------

//     _loadLowQuality();
//   }

//   // ============================================================
//   // Dispose
//   // ============================================================

//   @override
//   void dispose() {
//     _lowQualityTimer?.cancel();
//     _highQualityTimer?.cancel();

//     _lowRequestId++;
//     _highRequestId++;

//     // HIGH က ReaderSingleThreadItem lifetime ပဲ။
//     _highQualityImage = null;
//     _imagePro?.evict();

//     _subscription?.cancel();
//     _visiblePageSub?.cancel();

//     super.dispose();
//   }

//   // ============================================================
//   // Visible Page
//   // ============================================================

//   void _checkVisible() {
//     if (!mounted) return;

//     final visiblePages = widget.stateController.state.visiablePages;

//     final pageIndex = widget.offset.pageIndex;

//     if (!visiblePages.contains(pageIndex)) {
//       // Visible မဟုတ်တော့ရင် pending HIGH ကို cancel
//       // လုပ်ထားတာက ပိုကောင်းတယ်။
//       _highQualityTimer?.cancel();

//       return;
//     }

//     // LOW ရပြီးမှ HIGH schedule လုပ်မယ်။
//     if (_lowQualityImage != null) {
//       _scheduleHighQuality();
//     }
//   }

//   // ============================================================
//   // State Event
//   // ============================================================

//   void _onStateEvent(ReaderEvent e) {
//     if (e is UpdateVisiblePages) return;
//     if (e is ScrollbarDragEvent) {
//       // print('ScrollbarDragEvent: ${e.dragEnd}');
//       if (e.dragEnd) {
//         return;
//       }
//     }
//     // print('[ReaderSingleThreadItem]: $e');
//     // --------------------------------
//     // Zoom / Mobile Scale
//     // --------------------------------

//     if (e.zoomAndScaledChanged) {
//       _scheduleLowQuality();
//       return;
//     }

//     // --------------------------------
//     // User Jump
//     // --------------------------------

//     if (e is UserJumpChanged ||
//         e is MobileScrollEnd ||
//         e is ScrollbarDragEvent) {
//       _scheduleLowQuality();
//       return;
//     }
//   }

//   // ============================================================
//   // Schedule LOW
//   // ============================================================

//   void _scheduleLowQuality() {
//     if (!mounted) return;

//     // User က ဆက် zoom / scale / jump လုပ်နေသရွေ့
//     // timer ကို reset လုပ်မယ်။
//     _lowQualityTimer?.cancel();

//     // HIGH pending ဖြစ်နေရင်လည်း cancel။
//     //
//     // လက်ရှိ layout မတည်ငြိမ်သေးတဲ့အတွက်
//     // HQ ကို မစသင့်သေးဘူး။
//     _highQualityTimer?.cancel();

//     _lowQualityTimer = Timer(_lowQualityDelay, _loadLowQuality);
//   }

//   // ============================================================
//   // Schedule HIGH
//   // ============================================================

//   void _scheduleHighQuality() {
//     if (!mounted) return;
//     if (_lowQualityImage == null) return;
//     if (_highQualityImage != null) return;

//     final visiblePages = widget.stateController.state.visiablePages;

//     if (!visiblePages.contains(widget.offset.pageIndex)) return;

//     _highQualityTimer?.cancel();

//     _highQualityTimer = Timer(_highQualityDelay, _loadHighQuality);
//   }

//   // ============================================================
//   // LOW QUALITY
//   // ============================================================

//   Future<void> _loadLowQuality() async {
//     if (!mounted) return;

//     final state = widget.stateController.state;

//     final quality = state.pageImageLowQuality;

//     final width = widget.offset.width;
//     final height = widget.offset.height;

//     final imageType = widget.stateController.state.renderImageType;

//     // --------------------------------
//     // Same size
//     // --------------------------------

//     if (_lastWidth == width && _lastHeight == height) {
//       if (_lowQualityImage != null) {
//         _scheduleHighQuality();
//       }

//       return;
//     }

//     final pageIndex = widget.offset.pageIndex;

//     final requestId = ++_lowRequestId;

//     // --------------------------------
//     // Cache
//     // --------------------------------

//     final cached = widget.imageCache.get(
//       pageIndex,
//       width: width,
//       height: height,
//     );

//     if (cached != null) {
//       if (!mounted || requestId != _lowRequestId) {
//         return;
//       }

//       _lastWidth = width;
//       _lastHeight = height;

//       // Size ပြောင်းသွားတဲ့အတွက်
//       // old HQ ကို မပြသင့်တော့ဘူး။
//       _highQualityImage = null;
//       _highRequestId++;

//       setState(() {
//         _lowQualityImage = cached;
//       });

//       // LOW ပြီးပြီ။
//       // Visible ဖြစ်ရင် HQ schedule.
//       _scheduleHighQuality();

//       return;
//     }

//     // --------------------------------
//     // Render LOW
//     // --------------------------------

//     final image = await widget.worker.getImageLowQuality(
//       pageIndex,
//       quality: quality,
//       targetHeight: height.toInt(),
//       targetWidth: width.toInt(),
//       renderImageType: imageType,
//     );

//     if (!mounted || requestId != _lowRequestId) {
//       return;
//     }

//     final bytes = image.unwrap();

//     // --------------------------------
//     // Cache LOW
//     // --------------------------------

//     widget.imageCache.put(
//       pageIndex,
//       bytes,
//       width: width,
//       height: height,
//       quality: quality,
//     );

//     _lastWidth = width;
//     _lastHeight = height;

//     // Old HQ ကို invalidate လုပ်မယ်။
//     _highQualityImage = null;
//     _highRequestId++;

//     setState(() {
//       _lowQualityImage = bytes;
//     });

//     // --------------------------------
//     // LOW ပြီးပြီ
//     // --------------------------------

//     _scheduleHighQuality();
//   }

//   // ============================================================
//   // HIGH QUALITY
//   // ============================================================

//   Future<void> _loadHighQuality() async {
//     if (!mounted) return;

//     // LOW မပြီးသေးရင် မလုပ်ပါနဲ့။
//     if (_lowQualityImage == null) return;

//     // HIGH ရှိပြီးသား
//     if (_highQualityImage != null) return;

//     // လက်ရှိ page က REAL visible ဖြစ်သေးလား
//     final visiblePages = widget.stateController.state.visiablePages;

//     if (!visiblePages.contains(widget.offset.pageIndex)) {
//       return;
//     }

//     final state = widget.stateController.state;

//     final quality = state.pageImageHeightQuality;

//     final width = widget.offset.width;
//     final height = widget.offset.height;

//     final imageType = state.renderImageType;

//     final pageIndex = widget.offset.pageIndex;

//     final requestId = ++_highRequestId;

//     // --------------------------------
//     // Render HIGH
//     // --------------------------------

//     final image = await widget.worker.getImageHighQuality(
//       pageIndex,
//       quality: quality,
//       targetHeight: height.toInt(),
//       targetWidth: width.toInt(),
//       renderImageType: imageType,
//     );

//     if (!mounted || requestId != _highRequestId) {
//       return;
//     }

//     // --------------------------------
//     // HIGH = memory only
//     // --------------------------------

//     final bytes = image.unwrap();

//     _highQualityImage = bytes;

//     setState(() {});
//   }

//   // ============================================================
//   // Build
//   // ============================================================

//   @override
//   Widget build(BuildContext context) {
//     return StreamBuilder(
//       stream: widget.stateController.stream.whereType<ScrollbarDragEvent>(),
//       builder: (context, asyncSnapshot) {
//         return _body;
//       },
//     );
//   }

//   Widget get _body {
//     if (widget.stateController.state.scrollbarDragging) {
//       final iconSize = min(widget.offset.width, widget.offset.height) * 0.4;
//       return Icon(Icons.image_not_supported_outlined, size: iconSize);
//     }

//     final footerBuilder = widget.controller.widgetBuilder.footerBuilder;

//     return Column(
//       children: [
//         Expanded(child: _buildImage()),

//         if (footerBuilder != null) footerBuilder(context, widget.offset),
//       ],
//     );
//   }

//   // ============================================================
//   // Image
//   // ============================================================

//   MemoryImage? _imagePro;

//   Widget _buildImage() {
//     final image = _highQualityImage ?? _lowQualityImage;

//     if (image == null) {
//       final pageImageLoadingBuilder =
//           widget.controller.widgetBuilder.pageImageLoadingBuilder;
//       if (pageImageLoadingBuilder != null) {
//         return Center(child: pageImageLoadingBuilder(context, widget.offset));
//       }
//       return const Center(child: CircularProgressIndicator());
//     }
//     _imagePro = MemoryImage(image);

//     return SizedBox.expand(
//       child: Image(
//         image: _imagePro!,
//         fit: .fitWidth,
//         width: widget.offset.width,
//         gaplessPlayback: true,
//         filterQuality: FilterQuality.high,
//       ),
//     );
//     // return SizedBox.expand(
//     //   child: Image.memory(
//     //     image,
//     //     fit: .fitWidth,
//     //     width: widget.offset.width,
//     //     gaplessPlayback: true,
//     //     filterQuality: FilterQuality.high,
//     //   ),
//     // );
//   }
// }

// //   void printImageMemory() {
// //     final cache = PaintingBinding.instance.imageCache;

// //     debugPrint('''
// // ========== IMAGE CACHE ==========
// // Current Count   : ${cache.currentSize}
// // Current Bytes   : ${cache.currentSizeBytes / 1024 / 1024} MB
// // Live Count      : ${cache.liveImageCount}
// // Pending Count   : ${cache.pendingImageCount}
// // Maximum Count   : ${cache.maximumSize}
// // Maximum Bytes   : ${cache.maximumSizeBytes / 1024 / 1024} MB
// // =================================
// // ''');
// //   }
