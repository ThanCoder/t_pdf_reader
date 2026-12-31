// ignore_for_file: public_member_api_docs

import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/reader/t_pdf_reader.dart';
import 'package:t_pdf_reader/src/core/reader/ui_builder/tpdf_ui_builder.dart';

class PdfScrollbar extends StatelessWidget {
  const new({
    super.key,
    required this.controller,
    required this.contentHeight,
    required this.onScroll,
    required this.uiBuilder,
  });
  final TPdfUiBuilder uiBuilder;
  final StateController controller;
  final double contentHeight;
  final ValueChanged<double> onScroll;

  @override
  Widget build(BuildContext context) {
    final double scrollOffset = controller.state.pageState.scrollOffset;
    final double viewportHeight = controller.state.screenHeight;

    if (contentHeight <= viewportHeight || viewportHeight <= 0) {
      return const SizedBox.shrink();
    }

    final maxScroll = contentHeight - viewportHeight;

    final scrollbarBuilder = uiBuilder.widgetBuilder.scrollbarBuilder;
    if (scrollbarBuilder == null) {
      return const SizedBox.shrink();
    }

    final scrollbar = scrollbarBuilder(context);

    // final thumbWidth = scrollbar.thumbWidth;
    // final thumbHeight = math
    //     .max(32.0, viewportHeight * viewportHeight / contentHeight)
    //     .clamp(0.0, viewportHeight);

    // final maxThumbTravel = viewportHeight - thumbHeight;
    // final thumbTop = (scrollOffset / maxScroll * maxThumbTravel).clamp(
    //   0.0,
    //   maxThumbTravel,
    // );

    final thumbWidth = scrollbar.thumbWidth;
    final thumbHeight = scrollbar.thumbHeight.clamp(0.0, viewportHeight);

    final maxThumbTravel = viewportHeight - thumbHeight;

    final thumbTop = (scrollOffset / maxScroll * maxThumbTravel).clamp(
      0.0,
      maxThumbTravel,
    );

    return _default(
      maxScroll: maxScroll,
      maxThumbTravel: maxThumbTravel,
      thumbHeight: thumbHeight,
      thumbTop: thumbTop,
      thumbWidth: thumbWidth,
      child: scrollbar.builder,
    );
  }

  Widget _default({
    required double thumbWidth,
    required double thumbTop,
    required double thumbHeight,
    required double maxScroll,
    required double maxThumbTravel,
    required Widget child,
  }) {
    return SizedBox(
      width: thumbWidth,
      child: Stack(
        children: [
          Positioned(
            top: thumbTop,
            left: 2,
            right: 2,
            height: thumbHeight,
            child: GestureDetector(
              onVerticalDragUpdate: (details) {
                if (maxThumbTravel <= 0) return;

                final scrollDelta =
                    details.delta.dy * maxScroll / maxThumbTravel;

                onScroll(scrollDelta);
              },
              onVerticalDragStart: (details) {
                controller.stopScrollAnimation();
                controller.addEvent(.scrollbarDragStart());
              },
              onVerticalDragEnd: (details) {
                controller.addEvent(.scrollbarDragEnd());
              },
              onVerticalDragCancel: () {
                controller.addEvent(.scrollbarDragEnd());
              },

              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
