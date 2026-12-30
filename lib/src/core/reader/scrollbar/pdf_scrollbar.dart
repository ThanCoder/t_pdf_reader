// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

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
    // final PdfScrollbarConfig config = controller.state.scrollbarConfig;
    final double scrollOffset = controller.state.pageState.scrollOffset;
    final double viewportHeight = controller.state.screenHeight;

    if (contentHeight <= viewportHeight || viewportHeight <= 0) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final maxScroll = contentHeight - viewportHeight;

    final thumbHeight = math
        .max(32.0, viewportHeight * viewportHeight / contentHeight)
        .clamp(0.0, viewportHeight);

    final maxThumbTravel = viewportHeight - thumbHeight;

    final thumbTop = maxScroll <= 0
        ? 0.0
        : (scrollOffset / maxScroll * maxThumbTravel).clamp(
            0.0,
            maxThumbTravel,
          );

    return SizedBox(
      width: 16,
      child: Stack(
        children: [
          Positioned.fill(
            child: Center(
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                  color: colorScheme.onSurface.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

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

              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
