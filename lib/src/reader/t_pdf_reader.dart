// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:t_pdf_reader/src/reader/controllers/types/page_offset.dart';
import 'package:t_pdf_reader/src/reader/controllers/types/scrollbar_info.dart';
import 'package:t_pdf_reader/src/reader/page_image_worker/i_page_image_worker.dart';
import 'package:t_pdf_reader/src/reader/ui/reader_list_item.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/controller_stream.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/empty_controllers/controller_stream_empty.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/interfaces/i_controller_stream.dart';
import 'package:t_pdf_reader/src/reader/controllers/reader_state_controller.dart';
import 'package:t_pdf_reader/src/reader/ui/reader_scrollbar.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/controller_action.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/controller_state.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/empty_controllers/controller_action_empty.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/empty_controllers/controller_state_empty.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/interfaces/i_controller_action.dart';
import 'package:t_pdf_reader/src/reader/ui_controllers/interfaces/i_controller_state.dart';
import 'package:t_pdf_reader/src/reader/utils/page_offset_utils.dart';

part 'logic/reader_animate_logic.dart';
part 'logic/reader_init_mixin.dart';
part 'logic/reader_pdf_list_logic.dart';
part 'logic/reader_scrollbar_logic.dart';
part 'logic/reader_ui_event_listener_logic.dart';
part 'logic/reader_keyboard_listener_logic.dart';
part 'ui_controllers/t_pdf_controller.dart';
part 'ui_controllers/interfaces/i_t_pdf_controller.dart';

class TPdfReader extends StatefulWidget {
  const TPdfReader({
    super.key,
    required this.path,
    this.password,
    required this.controller,
  });

  final String path;
  final String? password;
  final TPdfController controller;

  @override
  State<TPdfReader> createState() => _TPdfReaderState();
}

class _TPdfReaderState extends State<TPdfReader>
    with
        ReaderInitMixin,
        SingleTickerProviderStateMixin,
        ReaderAnimateLogic,
        ReaderUiEventListenerLogic,
        ReaderScrollbarLogic,
        ReaderPdfListLogic,
        ReaderKeyboardListenerLogic {
  @override
  _TPdfReaderState get state => this;

  @override
  late final worker = controller.pageImageWorkerType.createThread();

  @override
  TPdfController get controller => widget.controller;

  @override
  final ReaderStateController stateController = ReaderStateController();

  void updateState() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  FocusNode keyboardFocusNode = FocusNode();

  @override
  late final AnimationController animationController;

  StreamSubscription? _visiableSub;
  @override
  void initState() {
    // attach TController
    widget.controller._attach(stateController);
    animationController = AnimationController.unbounded(vsync: this);
    initReaderAnimation();
    super.initState();
    onReaderInit();
    _visiableSub = stateController.stream
        .whereType<UpdateVisiblePages>()
        .listen((_) {
          stateController.highImageCache.clear();
        });
  }

  @override
  void onReaderLoaded() {
    stateController.state.isReady = true;
    stateController.addEvent(ReaderReady());
    keyboardFocusNode.requestFocus();
  }

  @override
  void dispose() {
    animationController.dispose();
    worker.close();
    widget.controller._detach(stateController);
    stateController.dipose();
    keyboardFocusNode.dispose();
    stateController.clearImageCache();
    _visiableSub?.cancel();
    debugClearImageCache();
    super.dispose();
  }

  Future<void> debugClearImageCache() async {
    final cache = PaintingBinding.instance.imageCache;

    // print('Clear: ${cache.currentSizeBytes / 1024 / 1024} MB');

    cache.clear();
    cache.clearLiveImages();

    await Future.delayed(const Duration(seconds: 2));
  }

  String? error;
  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      if (controller.widgetBuilder.loadingBuilder != null) {
        return controller.widgetBuilder.loadingBuilder!(
          context,
          isLoading,
          null,
        );
      }
      return Center(child: CircularProgressIndicator.adaptive());
    }
    if (error != null) {
      if (controller.widgetBuilder.errorBuilder != null) {
        return controller.widgetBuilder.errorBuilder!(context, error!);
      }
      return Center(
        child: Text(error!, style: TextStyle(color: Colors.red)),
      );
    }
    return _viewer;
  }

  Widget get _viewer {
    final pdfViewerBackgroundWidget =
        widget.controller.widgetBuilder.pdfViewerBackgroundWidget;

    return listenAllUiEvent(
      childBuilder: (constraints) {
        return listenReaderKeyboardEvents(
          child: Stack(
            fit: .expand,
            children: [
              if (pdfViewerBackgroundWidget != null)
                pdfViewerBackgroundWidget(context)
              else
                Container(color: Colors.grey),

              buildPdfListWidget(constraints),
              buildScrollbarWidget(constraints),
              // testHeaderWidget(),
            ],
          ),
        );
      },
    );
  }
}
