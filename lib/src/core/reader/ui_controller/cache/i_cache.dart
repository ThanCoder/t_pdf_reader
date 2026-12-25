import 'package:t_pdf_reader/src/core/reader/cache/pdf_page_cache.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

sealed class ICache {
  const new();

  PdfPageCache get lowImageCache;
  PdfPageCache get highImageCache;

  factory ICache.empty() => const EmptyCache();
  factory ICache.uiCache(StateController controller) => UiCache(controller);
}

class UiCache extends ICache {
  final StateController _controller;
  const new(this._controller);
  @override
  PdfPageCache get highImageCache => _controller.highImageCache;

  @override
  PdfPageCache get lowImageCache => _controller.lowImageCache;
}

class EmptyCache extends ICache {
  const new();

  @override
  // TODO: implement highImageCache
  PdfPageCache get highImageCache => throw UnimplementedError();

  @override
  // TODO: implement lowImageCache
  PdfPageCache get lowImageCache => throw UnimplementedError();
}
