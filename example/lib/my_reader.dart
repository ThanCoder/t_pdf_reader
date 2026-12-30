// ignore_for_file: avoid_print

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';
import 'package:than_pkg/than_pkg.dart';

class MyReader extends StatefulWidget {
  const MyReader({super.key, required this.path});
  final String path;

  @override
  State<MyReader> createState() => _MyReaderState();
}

class _MyReaderState extends State<MyReader> {
  final TPdfController controller = .new();

  @override
  void initState() {
    /*
    final st = Stopwatch();
    st.start();
    controller = TPdfController(
      pageImageWorkerType: .singleThread,
      widgetBuilder: TPdfWidgetBuilder(
        footerBuilder: (context, pageOffset) => Container(
          width: pageOffset.width,
          color: Colors.white,
          child: Center(
            child: Text(
              'Page: ${pageOffset.pageIndex + 1}',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
      ),
      eventBuilder: .new(
        onKeyEventAfterConfig: (node, event) {
          if (event is KeyDownEvent) {
            if (event.physicalKey == .arrowDown) {
              print('custom down');
              return .handled;
            }
          }
          return .ignored;
        },
      ),
    );
    controller.attached.listen((_) {
      controller.stream.ready.listen((event) {
        // controller.action.jumpPage(4);
        // controller.action.setFitZoom();
        st.stop();
        print('reader ready');
        print('ready timer: ${st.elapsed.inMilliseconds}ms');
        // controller.action.setZoom(1.7000000000000006);
        // controller.action.
      });
      // controller.stream.zoomChanged.listen((_) {
      //   print(
      //     'zoom: ${controller.state.zoom} - currentOffsetX: ${controller.state.currentOffsetX}',
      //   );
      // });
    });
    */

    super.initState();
    if (Platform.isAndroid) {
      ThanPkg.android.app.showFullScreen();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
    if (Platform.isAndroid) {
      ThanPkg.android.app.hideFullScreen();
      ThanPkg.android.app.requestOrientation(type: .portrait);
    }
  }

  bool darkMode = false;
  bool _isLandscaped = false;

  // void jumpPage() {
  //   PdfPageJumpDialog.show(context, controller);
  // }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: darkMode ? .dark() : .light(),
      child: Scaffold(
        appBar: Platform.isAndroid ? null : AppBar(title: Text('Pdf Reader')),
        body: Stack(
          children: [
            Positioned.fill(
              top: 50,
              child: ColorFiltered(
                colorFilter: .mode(
                  Colors.white,
                  darkMode ? .difference : .dstIn,
                ),
                child: TPdfReader.file(
                  File(widget.path),
                  controller: controller,
                  uiBuilder: .defaultConfig(),
                  // uiBuilder: .new(
                  //   widgetBuilder: .new(
                  //     errorBuilder: (context, errorMessage) =>
                  //         Center(child: Text('ငါက error: $errorMessage')),
                  //   ),
                  // ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 50,
              child: testHeaderWidget(),
            ),
          ],
        ),
      ),
    );
  }

  Widget testHeaderWidget() {
    return Builder(
      builder: (context) {
        final col = Theme.of(context).colorScheme;
        return Container(
          color: col.surfaceContainerLow,
          child: SingleChildScrollView(
            scrollDirection: .horizontal,
            child: StreamBuilder(
              stream: controller.event.attached,
              builder: (context, asyncSnapshot) {
                if (!controller.isAttached) {
                  return Text('Not Attached');
                }
                return Row(
                  spacing: 8,
                  children: [
                    _landscapedToggler(),
                    PdfPageListener(controller: controller),
                    PdfZoomOut(controller: controller),
                    PdfZoomIn(controller: controller),
                    // PdfZoomListener(controller: controller),
                    IconButton(
                      onPressed: () {
                        darkMode = !darkMode;
                        setState(() {});
                      },
                      icon: Icon(
                        darkMode
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                      ),
                    ),
                    PdfScrollbarToggler(controller: controller),
                    PdfLowCacheImageListener(controller: controller),
                    PdfHighCacheImageListener(controller: controller),

                    // PdfRenderImageTypeView(controller: controller),
                    PdfVisiableCachedPageView(controller: controller),
                    PdfPreloadPageView(controller: controller),
                    // PdfThreadLabelView(controller: controller),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _landscapedToggler() {
    return IconButton(
      onPressed: () async {
        if (!Platform.isAndroid) return;
        _isLandscaped = !_isLandscaped;
        ThanPkg.android.app.requestOrientation(
          type: _isLandscaped ? .landscape : .portrait,
        );
      },
      icon: Icon(Icons.rotate_right),
    );
  }
}
