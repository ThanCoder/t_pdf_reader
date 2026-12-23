import 'dart:async';
import 'dart:typed_data';

part 'page_image_cache_item.dart';
part 'page_image_cache_event.dart';

// ignore: public_member_api_docs
class PageImageCache {
  // ignore: public_member_api_docs
  PageImageCache({this.maxCount = 600, this.maxSizeBytes = 30 * 1024 * 1024});

  /// max cont
  int maxCount;

  /// max size
  int maxSizeBytes;

  final _cache = <int, PageImageCacheItem>{};

  final _con = StreamController<PageImageCacheEvent>.broadcast();

  /// events
  Stream<PageImageCacheEvent> get stream => _con.stream;

  /// count
  int get count => _cache.length;

  int _currentSize = 0;

  /// size
  int get size => _currentSize;

  /// set config
  void setConfig(int maxCount, int maxSizeBytes) {
    this.maxCount = maxCount;
    this.maxSizeBytes = maxSizeBytes;

    _evict();

    _con.add(const PageImageCacheConfigChanged());
  }

  /// put
  void put(
    int pageIndex,
    Uint8List data, {
    required double width,
    required double height,
    required int quality,
  }) {
    final old = _cache.remove(pageIndex);

    if (old != null) {
      _currentSize -= old.data.length;
    }

    final item = PageImageCacheItem(data: data, width: width, height: height);

    _cache[pageIndex] = item;

    _currentSize += data.length;

    _evict();

    _con.add(const PageImageCachePut());
  }

  /// exists cache
  bool exists(int page, {required double width, required double height}) {
    final item = _cache[page];
    if (item == null) return false;

    final matches = item.width == width && item.height == height;

    if (!matches) {
      return false;
    }
    return true;
  }

  /// get data
  Uint8List? get(int page) {
    final item = _cache[page];

    if (item == null) return null;

    // LRU
    _cache.remove(page);
    _cache[page] = item;

    return item.data;
  }

  /// get data
  Uint8List? getWH(int page, {required double width, required double height}) {
    final item = _cache[page];

    if (item == null) return null;

    final matches = item.width == width && item.height == height;

    if (matches) {
      // LRU
      _cache.remove(page);
      _cache[page] = item;

      return item.data;
    }
    return null;
  }

  void _evict() {
    while (_cache.isNotEmpty &&
        (_cache.length > maxCount || size > maxSizeBytes)) {
      final oldestKey = _cache.keys.first;
      _cache.remove(oldestKey);
    }
  }

  /// remove data
  void remove(int page) {
    final item = _cache.remove(page);

    if (item != null) {
      _currentSize -= item.data.length;
    }

    _con.add(PageImageCacheRemove(page));
  }

  /// all clear
  void clear() {
    _cache.clear();
    _currentSize = 0;

    _con.add(const PageImageCacheClear());
  }

  /// close event
  void close() {
    _con.close();
  }
}

/// pdf cache ext
extension ImageCacheStreamExt on Stream<PageImageCacheEvent> {
  /// type
  Stream<T> whereType<T extends PageImageCacheEvent>() {
    return where((event) => event is T).cast<T>();
  }
}
