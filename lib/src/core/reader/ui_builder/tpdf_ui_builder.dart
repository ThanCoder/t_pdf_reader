import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/reader/scrollbar/pdf_scrollbar_config.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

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
}

/// reader event builder
class TPdfEventBuilder {
  /// reader event builder
  const new({this.onKeyEventBeforeConfig, this.onKeyEventAfterConfig});

  /// before key config
  final KeyEventResult Function(FocusNode node, KeyEvent event)?
  onKeyEventBeforeConfig;

  /// after key config
  final KeyEventResult Function(FocusNode node, KeyEvent event)?
  onKeyEventAfterConfig;
}

/// ui widget builder
class TPdfWidgetBuilder {
  /// ui widget builder
  const new({
    this.scrollbarBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.placeholderBuilder,
    // this.footerBuilder,
    // this.pageImageLoadingBuilder,
    this.pdfViewerBackgroundWidget,
  });

  /// reader background color
  final Widget Function(BuildContext context)? pdfViewerBackgroundWidget;
  // final Widget Function(BuildContext context, PageOffset offset)?
  // pageImageLoadingBuilder;
  // final Widget Function(BuildContext context, PageOffset pageOffset)?
  // footerBuilder;
  /// reader loader
  final Widget Function(BuildContext context, bool isLoading, double? progress)?
  loadingBuilder;

  /// error widget
  final Widget Function(BuildContext context, String errorMessage)?
  errorBuilder;

  /// placeholder widget
  final Widget Function(BuildContext context)? placeholderBuilder;

  /// ### default Widgets
  ///
  /// `defaultScrollbar1`,`defaultScrollbarMinimal`,`defaultScrollbarNeon`,`defaultScrollbarCyber`,
  /// `defaultScrollbarAurora`,`defaultScrollbarGlass`,
  /// `defaultScrollbarCyberDots`,`defaultScrollbarGlow`,
  ///
  /// ### Example
  /// ```
  /// scrollbarBuilder: (context, page) {
  ///   return defaultScrollbar1; // default
  ///   //custom
  ///   return .new(
  ///     widgetInfo: .new(thumbWidth: 20, thumbHeight: 40),
  ///     builder: defaultScrollbarGlow(thumbWidth: 20, thumbHeight: 40),
  ///   );
  /// },
  /// ```
  final ScrollbarBuilder Function(BuildContext context, int page)?
  scrollbarBuilder;
}

/// ui scrollbar
class ScrollbarBuilder {
  /// config
  final PdfScrollbarConfig config;

  /// builder
  final Widget builder;

  /// ui scrollbar
  const new({required this.config, required this.builder});
}
