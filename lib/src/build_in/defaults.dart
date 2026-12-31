import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/build_in/scrollbar/scrollbar_builder.dart';
import 'package:t_pdf_reader/src/core/reader/ui_builder/tpdf_ui_builder.dart';

/// default scroolbar
ScrollbarBuilder defaultScrollbarBuilder(BuildContext context) => .scrollbar1();

/// default footer builder
Widget defaultFooterBuilder(
  BuildContext context,
  PageItem pageItem,
) => Container(
  color: Colors.white,
  width: pageItem.width,
  height: pageItem.itemSpacing,
  child: Row(
    mainAxisAlignment: .center,
    children: [
      Expanded(
        child: Center(
          child: Text(
            'Quality: ${pageItem.quality?.name}- Page: ${pageItem.pageIndex + 1}',
            maxLines: 1,
            overflow: .ellipsis,
            style: TextStyle(
              fontWeight: .bold,
              fontSize: 16,
              color: Colors.red,
            ),
          ),
        ),
      ),
    ],
  ),
);
