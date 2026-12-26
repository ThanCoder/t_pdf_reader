import 'dart:async';
import 'dart:typed_data';

import 'package:than_pdf_engine/core/models/page_size.dart';

enum ImageQuality { low, high }

sealed class PdfPageCacheEvent {
  const new();
  factory PdfPageCacheEvent.add(int size) => CacheAdd(size);
  factory PdfPageCacheEvent.remove(int size) => CacheRemove(size);
  factory PdfPageCacheEvent.removeAll() => const CacheRemoveAll();
}

class CacheAdd extends PdfPageCacheEvent {
  final int size;
  const new(this.size);
}

class CacheRemove extends PdfPageCacheEvent {
  final int size;
  const new(this.size);
}

class CacheRemoveAll extends PdfPageCacheEvent {
  const new();
}

class PdfPageCache {
  /// cache map
  final Map<int, PageImage> _cache = {};

  /// cache limit
  final int limit;
  new({this.limit = 100});
  final _con = StreamController<PdfPageCacheEvent>.broadcast();
  Stream<PdfPageCacheEvent> get event => _con.stream;

  /// exists cache
  bool exists(PageSize page) => _cache.containsKey(page.pageIndex);

  int _size = 0;

  /// cache size
  int get size => _size;

  /// cache count
  int get count => _cache.keys.length;

  void add(PageSize page, PageImage img) {
    _cache[page.pageIndex] = img;
    _size += img.data.length;
    _con.add(.add(size));
  }

  PageImage? getCacheOrNull(PageSize page) {
    if (exists(page)) {
      return _cache[page.pageIndex];
    }
    return null;
  }

  void clearAll() {
    _cache.clear();
    _size = 0;
    _con.add(.removeAll());
  }
}

class PageImage {
  final Uint8List data;
  final ImageQuality quality;
  final double width;
  final double height;

  const new({
    required this.data,
    required this.quality,
    required this.width,
    required this.height,
  });

  PageImage copyWith({
    Uint8List? data,
    ImageQuality? quality,
    double? width,
    double? height,
  }) {
    return PageImage(
      data: data ?? this.data,
      quality: quality ?? this.quality,
      width: width ?? this.width,
      height: height ?? this.height,
    );
  }
}
