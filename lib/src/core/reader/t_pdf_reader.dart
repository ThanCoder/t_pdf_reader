import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/reader/scrollbar/pdf_scrollbar_config.dart';
import 'package:t_pdf_reader/src/core/reader/ui_builder/tpdf_ui_builder.dart';
import 'package:t_pdf_reader/src/core/utils.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

import 'package:t_pdf_reader/src/core/reader/state/page_logic.dart';
import 'package:t_pdf_reader/src/core/reader/ui_controller/action/i_action.dart';
import 'package:t_pdf_reader/src/core/reader/ui_controller/cache/i_cache.dart';
import 'package:t_pdf_reader/src/core/reader/ui_controller/state/i_state.dart';

import 'cache/pdf_page_cache.dart';
import 'req_handler/image_request_handler.dart';
import 'scrollbar/pdf_scrollbar.dart';
import 'ui_controller/stream/i_stream.dart';

part 'pdf_item/pdf_page_item.dart';
part 'state/pdf_controller_event.dart';
part 'state/pdf_controller_events.dart';
part 'state/pdf_reader_state.dart';
part 'state/state_controller.dart';
part 'ui_controller/controller/i_ui_controller.dart';
part 'ui_controller/controller/t_pdf_controller.dart';
part 'ui_controller/controller/t_pdf_controller_event.dart';
part 'worker/pdf_image_worker.dart';

/// pdf reader
class TPdfReader extends StatefulWidget {
  /// pdf reader
  const new({
    super.key,
    required this.controller,
    required this.source,
    required this.uiBuilder,
  });

  /// ui controller
  final TPdfController controller;

  /// pdf source
  ///
  /// not working `network`
  final PdfSource source;

  /// pdf ui builder
  final TPdfUiBuilder uiBuilder;

  /// local file
  factory TPdfReader.file(
    File file, {
    required TPdfController controller,
    TPdfUiBuilder? uiBuilder,
  }) => TPdfReader(
    controller: controller,
    source: .file(file),
    uiBuilder: uiBuilder ?? .empty(),
  );

  // factory TPdfReader.network(
  //   String url, {
  //   required TPdfController controller,
  // }) => TPdfReader(controller: controller, source: .network(url));

  @override
  State<TPdfReader> createState() => _TPdfReaderState();
}

class _TPdfReaderState extends State<TPdfReader>
    with SingleTickerProviderStateMixin {
  late final controller = widget.controller;
  late final stateController = StateController(
    controller: controller,
    imageWorker: .single(),
  );
  PdfReaderState get state => stateController.state;
  final _keyboardFocusNode = FocusNode();
  StreamSubscription? _subPageSizeChanged;

  @override
  void initState() {
    stateController.initScrollAnimation(this);
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());

    _subPageSizeChanged = stateController.events.listen((e) {
      if (e.isPageSizeChanged || e.isScreenSizeChanged) {
        stateController.highImageCache.clearAll();
        return;
      }
      if (e.hasInitalized) {
        stateController.fitZoom();
        // stateController.jumpPage(200);
        // stateController.setZoom(1.5600833125432632);
        // stateController.setOffsetX(9.100000000000023);
        // stateController.setPagePosition(
        //   .new(
        //     offsetX: 9.100000000000023,
        //     offsetY: 5741.065741728965,
        //     zoom: 1.5600833125432632,
        //   ),
        // );
        //         I/flutter (23499): scrollOffset: 5741.065741728965
        // I/flutter (23499): xPosition: 9.100000000000023
        // I/flutter (23499): zoom: 1.5600833125432632
      }
    });
    widget.controller._attach(stateController);
  }

  @override
  void dispose() {
    // print('scrollOffset: ${stateController.state.pageState.scrollOffset}');
    // print('xPosition: ${stateController.state.pageState.xPosition}');
    // print('zoom: ${stateController.state.zoom}');
    stateController.dispose();
    _subPageSizeChanged?.cancel();
    _keyboardFocusNode.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    await stateController._init(widget.source);
  }

  TPdfUiBuilder get uiBuilder => widget.uiBuilder;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: stateController.events.where(
        (e) => e.hasStateLoaded || e.isLoading || e.hasError,
      ),
      builder: (context, snapshot) {
        return _body;
      },
    );
  }

  Widget get _body {
    if (state.isLoading) {
      final loader = uiBuilder.widgetBuilder.loadingBuilder;
      if (loader != null) {
        return loader(context, true, null);
      }
      return Center(child: CircularProgressIndicator.adaptive());
    }
    if (state.isError) {
      final errorBuilder = uiBuilder.widgetBuilder.errorBuilder;
      if (errorBuilder != null) {
        return errorBuilder(context, state.err);
      }
      return Center(
        child: Text(
          state.err,
          style: TextStyle(fontSize: 19, fontWeight: .bold, color: Colors.red),
        ),
      );
    }
    return _keyboardListener;
  }

  Widget get _keyboardListener {
    return Focus(
      focusNode: _keyboardFocusNode,
      autofocus: true,
      onKeyEvent: (node, event) {
        // before config
        final before = uiBuilder.eventBuilder.onKeyEventBeforeConfig;
        if (before != null) {
          final result = before(node, event);

          if (result == KeyEventResult.handled) {
            return result;
          }
        }
        // Default config
        if (event is KeyDownEvent) {
          switch (event.logicalKey) {
            case LogicalKeyboardKey.arrowDown:
              stateController.scrollDown();
              return KeyEventResult.handled;

            case LogicalKeyboardKey.arrowUp:
              stateController.scrollUp();
              return KeyEventResult.handled;

            case LogicalKeyboardKey.pageDown:
              stateController.pageDown();
              return KeyEventResult.handled;
            case LogicalKeyboardKey.arrowRight:
              stateController.pageDown();
              return KeyEventResult.handled;

            case LogicalKeyboardKey.pageUp:
              stateController.pageUp();
              return KeyEventResult.handled;
            case LogicalKeyboardKey.arrowLeft:
              stateController.pageUp();
              return KeyEventResult.handled;
          }
        }
        // after config
        final afterCof = uiBuilder.eventBuilder.onKeyEventAfterConfig;
        if (afterCof != null) {
          return afterCof(node, event);
        }
        return .ignored;
      },

      child: _listener,
    );
  }

  Widget get _listener {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerSignal: (event) {
        if (event is PointerScrollEvent) {
          stateController.stopScrollAnimation();
          final dy = event.scrollDelta.dy;

          if (HardwareKeyboard.instance.isControlPressed) {
            if (dy < 0) {
              stateController.zoomIn();
            } else if (dy > 0) {
              stateController.zoomOut();
            }

            return;
          }

          stateController.scrollBy(dy);
        }
      },
      child: _mobileControls,
    );
  }

  double _initialZoom = 1.0;
  bool _isPinching = false;

  GestureDetector get _mobileControls {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,

      onScaleStart: (details) {
        stateController.stopScrollAnimation();

        _initialZoom = state.zoom;
        _isPinching = false;
      },

      onScaleUpdate: (details) {
        if (details.pointerCount == 1) {
          stateController.scrollBy(-details.focalPointDelta.dy);
        } else if (details.pointerCount >= 2) {
          _isPinching = true;

          // Pinch Zoom
          stateController.setZoom(_initialZoom * details.scale);

          // Horizontal movement
          stateController.setOffsetX(details.focalPointDelta.dx);
        }
      },

      onScaleEnd: (details) {
        if (!_isPinching) {
          stateController.fling(-details.velocity.pixelsPerSecond.dy);
        }
      },

      child: _layoutBuilder(),
    );
  }

  Widget _layoutBuilder() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;

        // Size မပြောင်းတဲ့အခါ update မလုပ်ပါနဲ့။
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (state.screenWidth != width || state.screenHeight != height) {
            stateController.stopScrollAnimation();
            stateController.updateViewport(width: width, height: height);
            stateController.addEvent(.screenSizeChanged());
          }
        });

        return _listWidget();
      },
    );
  }

  Widget _listWidget() {
    final pdfViewerBackgroundWidget =
        uiBuilder.widgetBuilder.pdfViewerBackgroundWidget;
    final scrollbarBuidler = uiBuilder.widgetBuilder.scrollbarBuilder;

    return StreamBuilder(
      stream: stateController.events.where(
        (e) => e.isVisiablePageChanged || e.isPdfScrollbarConfigChanged,
      ),
      builder: (context, asyncSnapshot) {
        final pages = state.pageState.allPages;

        final contentHeight = pages.isEmpty
            ? 0.0
            : pages.last.offsetY + pages.last.height;

        return Stack(
          children: [
            if (pdfViewerBackgroundWidget != null)
              pdfViewerBackgroundWidget(context)
            else
              Container(color: Colors.grey),

            for (final page in state.pageState.visiablePages)
              Positioned(
                key: ValueKey(page.index),
                top: page.offsetY - state.pageState.scrollOffset,
                left: page.offsetX + state.pageState.xPosition,
                width: page.width,
                height: page.height,
                child: PdfPageItem(
                  uiBuilder: uiBuilder,
                  controller: stateController,
                  page: page.toPageSize,
                ),
              ),

            if (scrollbarBuidler != null &&
                stateController.state.scrollbarConfig.enable)
              Positioned(
                top: stateController.state.scrollbarConfig.top,
                right: stateController.state.scrollbarConfig.right,
                bottom: stateController.state.scrollbarConfig.bottom,
                left: stateController.state.scrollbarConfig.left,
                child: PdfScrollbar(
                  uiBuilder: uiBuilder,
                  controller: stateController,
                  contentHeight: contentHeight,
                  onScroll: stateController.scrollBy,
                ),
              ),
          ],
        );
      },
    );
  }
}
