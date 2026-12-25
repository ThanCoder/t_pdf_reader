import 'dart:async';
import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/reader/ui_controller/action/i_action.dart';
import 'package:t_pdf_reader/src/core/reader/ui_controller/cache/i_cache.dart';

import 'package:than_pdf_engine/core/high_level_api/multi_worker/pdf_multi_worker.dart';
import 'package:than_pdf_engine/core/high_level_api/multi_worker/pdf_source.dart';
import 'package:than_pdf_engine/core/models/page_size.dart';

import 'cache/pdf_page_cache.dart';
import 'req_handler/image_request_handler.dart';

part 'state/pdf_controller_event.dart';
part 'ui_controller/t_pdf_controller.dart';
part 'pdf_item/pdf_page_item.dart';
part 'worker/pdf_image_worker.dart';
part 'state/pdf_reader_state.dart';
part 'state/state_controller.dart';

/// pdf reader
class TPdfReader extends StatefulWidget {
  const new({super.key, required this.controller, required this.source});

  /// ui controller
  final TPdfController controller;

  /// pdf source
  ///
  /// not working `network`
  final PdfSource source;

  /// local file
  factory TPdfReader.file(File file, {required TPdfController controller}) =>
      TPdfReader(controller: controller, source: .file(file));

  // factory TPdfReader.network(
  //   String url, {
  //   required TPdfController controller,
  // }) => TPdfReader(controller: controller, source: .network(url));

  @override
  State<TPdfReader> createState() => _TPdfReaderState();
}

class _TPdfReaderState extends State<TPdfReader> {
  late final stateController = StateController(
    controller: widget.controller,
    imageWorker: .single(),
  );
  PdfReaderState get state => stateController.state;

  StreamSubscription? _subPageSizeChanged;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());

    _subPageSizeChanged = stateController.events.listen((e) {
      if (e.isPageSizeChanged) {
        stateController.highImageCache.clearAll();
        return;
      }
    });
    widget.controller._attach(stateController);
  }

  @override
  void dispose() {
    stateController.dispose();
    _subPageSizeChanged?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    await stateController._init(widget.source);
  }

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
      return Center(child: CircularProgressIndicator.adaptive());
    }
    if (state.isError) {
      return Center(
        child: Text(
          state.err,
          style: TextStyle(fontSize: 19, fontWeight: .bold, color: Colors.red),
        ),
      );
    }
    return _notificationListener();
  }

  Widget _notificationListener() {
    return NotificationListener(
      onNotification: (notification) {
        if (notification is ScrollStartNotification) {
          // print('Scroll Start');
          state.scrollDragging = true;
          stateController._con.add(.scrollbarDragStart());
        }

        if (notification is ScrollEndNotification) {
          // print('Scroll End');
          state.scrollDragging = false;
          stateController._con.add(.scrollbarDragEnd());
        }

        return false;
      },
      child: _listener(),
    );
  }

  Widget _listener() {
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerSignal: (event) {
        if (event is PointerScrollEvent) {
          // animationController.stop();
          final dy = event.scrollDelta.dy;

          if (HardwareKeyboard.instance.isControlPressed) {
            if (dy < 0) {
              stateController.zoomIn();
            } else if (dy > 0) {
              stateController.zoomOut();
            }

            return;
          }

          // stateController.scrollBy(dy);
        }
      },
      child: _layoutBuilder(),
    );
  }

  Widget _layoutBuilder() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final olW = stateController.state.screenWidth;
        final olH = stateController.state.screenHeight;
        if (maxH != olH || maxW != olW) {
          stateController.state.screenWidth = maxW;
          stateController.state.screenHeight = maxH;
          stateController.addEvent(.screenSizeChanged());
        }

        return _root();
      },
    );
  }

  Widget _root() {
    return _listWidget();
  }

  Widget _listWidget() {
    return StreamBuilder(
      stream: stateController.events.pageSizeChanged,
      builder: (context, asyncSnapshot) {
        return ListView.builder(
          controller: stateController._scrollController,
          itemCount: state.pages.length,
          itemBuilder: (context, index) {
            final item = state.pages[index];
            return SizedBox(
              key: ValueKey(item.pageIndex),
              width: item.width,
              height: item.height,
              child: PdfPageItem(
                controller: stateController,
                page: state.pages[index],
              ),
            );
          },
        );
      },
    );
  }
}

/*


 */
