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
  ///
  /// `defaultFooterBuilder`
  ///
  /// `defaultScrollbarBuilder`
  const new({
    this.scrollbarBuilder,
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
  ///
  /// `defaultFooterBuilder`
  final Widget Function(BuildContext context, PageItem pageItem)? footerBuilder;

  /// reader loader
  final Widget Function(BuildContext context, bool isLoading, double? progress)?
  loadingBuilder;

  /// error widget
  final Widget Function(BuildContext context, String errorMessage)?
  errorBuilder;

  /// placeholder widget
  final Widget Function(BuildContext context)? placeholderBuilder;

  /// default Widgets
  ///
  ///```dart
  ///scrollbarBuilder: (context) => .aurora(),
  ///```
  ///
  ///
  /// `.scrollbar1`
  /// `.minimal`
  /// `.neon`
  /// `.cyber`
  /// `.aurora`
  /// `.gass`
  /// `.cyberDots`
  /// `.glow`
  final ScrollbarBuilder Function(BuildContext context)? scrollbarBuilder;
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
