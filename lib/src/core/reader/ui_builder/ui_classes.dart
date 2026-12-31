part of 'tpdf_ui_builder.dart';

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
    // this.scrollbarBuilder,
    this.loadingBuilder,
    this.errorBuilder,
    this.placeholderBuilder,
    this.footerBuilder,
    this.pageImageLoadingBuilder,
    this.pdfViewerBackgroundWidget,
  });

  /// reader background color
  final Widget Function(BuildContext context)? pdfViewerBackgroundWidget;

  /// page image loading
  final Widget Function(BuildContext context, PageItem pageItem)?
  pageImageLoadingBuilder;

  /// page image footer
  final Widget Function(BuildContext context, PageItem pageItem)? footerBuilder;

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
  // final ScrollbarBuilder Function(BuildContext context, int page)?
  // scrollbarBuilder;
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

/// pdf page item
class PageItem {
  /// pdf page item
  const new({
    required this.pageIndex,
    this.quality,
    required this.itemSpacing,
    required this.width,
    required this.renderImageType,
  });

  /// page width
  final double width;

  /// page index
  final int pageIndex;

  /// rendered image quality
  final ImageQuality? quality;

  /// item height or spacing
  final double itemSpacing;

  /// page image type
  final PageRenderImageType? renderImageType;
}
