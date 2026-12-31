part of 'pdf_page_cache.dart';

/// pdf image cache
enum ImageQuality {
  /// low quality
  low,

  /// high quality
  high,
}

/// event interface
sealed class PdfPageCacheEvent {
  const new();
  factory PdfPageCacheEvent.add(int size) => CacheAdd(size);
  factory PdfPageCacheEvent.remove(int size) => CacheRemove(size);
  factory PdfPageCacheEvent.removeAll() => const CacheRemoveAll();
}

/// PdfPageCacheEvent x
extension PdfPageCacheEventX on Stream<PdfPageCacheEvent> {
  /// add
  Stream<CacheAdd> get add => where((e) => e is CacheAdd).cast<CacheAdd>();

  /// remove
  Stream<CacheRemove> get remove =>
      where((e) => e is CacheRemove).cast<CacheRemove>();

  /// remove all
  Stream<CacheRemoveAll> get removeAll =>
      where((e) => e is CacheRemoveAll).cast<CacheRemoveAll>();
}

/// add event
class CacheAdd extends PdfPageCacheEvent {
  /// size
  final int size;

  ///new
  const new(this.size);
}

/// remove one
class CacheRemove extends PdfPageCacheEvent {
  /// size
  final int size;

  ///new
  const new(this.size);
}

///remove all
class CacheRemoveAll extends PdfPageCacheEvent {
  ///new
  const new();
}
