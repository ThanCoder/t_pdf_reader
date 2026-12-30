import 'package:t_pdf_reader/src/core/reader/cache/pdf_page_cache.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';
/// interface
sealed class ICache {
  const new();
  /// low cache
  PdfPageCache get lowImageCache;
  /// high cache
  PdfPageCache get highImageCache;

  factory ICache.empty() => const EmptyCache();
  factory ICache.uiCache(StateController controller) => UiCache(controller);
}
/// ui cache
class UiCache extends ICache {
  final StateController _controller;
  /// new
  const new(this._controller);
  @override
  PdfPageCache get highImageCache => _controller.highImageCache;

  @override
  PdfPageCache get lowImageCache => _controller.lowImageCache;
}
/// empty cache
class EmptyCache extends ICache {
  /// new
  const new();

  @override
  PdfPageCache get highImageCache => throw UnimplementedError();

  @override
  PdfPageCache get lowImageCache => throw UnimplementedError();
}
