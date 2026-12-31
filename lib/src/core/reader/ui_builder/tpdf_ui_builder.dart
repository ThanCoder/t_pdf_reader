import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/reader/cache/pdf_page_cache.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

part 'ui_classes.dart';

///reader ui builder
class TPdfUiBuilder {
  /// ui controller
  const new({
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

  ///
  /// `defaultFooterBuilder`
  ///
  /// `defaultScrollbarBuilder`
  factory TPdfUiBuilder.defaultBuilder() => .new(
    widgetBuilder: .new(
      footerBuilder: defaultFooterBuilder,
      scrollbarBuilder: defaultScrollbarBuilder,
    ),
    eventBuilder: .new(),
    pageImageWorkerType: .single,
  );
}
