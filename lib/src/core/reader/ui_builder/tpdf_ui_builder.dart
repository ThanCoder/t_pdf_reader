import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/reader/cache/pdf_page_cache.dart';
import 'package:t_pdf_reader/src/core/reader/scrollbar/pdf_scrollbar_config.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

part 'ui_classes.dart';

///reader ui builder
class TPdfUiBuilder {
  /// ui controller
  new({
    TPdfWidgetBuilder? widgetBuilder,
    TPdfEventBuilder? eventBuilder,
    this.pageImageWorkerType = .single,
  }) : widgetBuilder = widgetBuilder ?? const TPdfWidgetBuilder(),
       eventBuilder = eventBuilder ?? const TPdfEventBuilder();

  /// widget builder
  final TPdfWidgetBuilder widgetBuilder;

  /// ui event builder
  final TPdfEventBuilder eventBuilder;

  /// pdf worker type
  ///
  /// current! -> only work `.single`
  final PdfImageWorkerType pageImageWorkerType;

  /// empty
  factory TPdfUiBuilder.empty() {
    return TPdfUiBuilder(
      widgetBuilder: .new(),
      eventBuilder: .new(),
      pageImageWorkerType: .single,
    );
  }

  /// default config
  factory TPdfUiBuilder.defaultConfig() {
    return TPdfUiBuilder(
      widgetBuilder: .new(
        footerBuilder: (context, pageItem) => Container(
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
        ),
      ),
      eventBuilder: .new(),
      pageImageWorkerType: .single,
    );
  }
}
