import 'dart:async';
import 'dart:typed_data';

import 'package:than_pdf_engine/core/models/page_size.dart';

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

/// page cache
class PdfPageCache {
  /// cache map
  final Map<int, PageImage> _cache = {};

  /// cache limit
  final int limit;

  ///new
  new({this.limit = 100});
  final _con = StreamController<PdfPageCacheEvent>.broadcast();

  /// cache event
  Stream<PdfPageCacheEvent> get event => _con.stream;

  /// exists cache
  bool exists(PageSize page) => _cache.containsKey(page.pageIndex);

  int _size = 0;

  /// cache size
  int get size => _size;

  /// cache count
  int get count => _cache.keys.length;

  /// add cache
  void add(PageSize page, PageImage img) {
    _cache[page.pageIndex] = img;
    _size += img.data.length;
    _con.add(.add(size));
  }

  /// cache or null
  PageImage? getCacheOrNull(PageSize page) {
    if (exists(page)) {
      return _cache[page.pageIndex];
    }
    return null;
  }

  /// clear all cache
  void clearAll() {
    _cache.clear();
    _size = 0;
    _con.add(.removeAll());
  }
}

/// page image
class PageImage {
  /// date
  final Uint8List data;

  /// quality
  final ImageQuality quality;

  /// page W
  final double width;

  /// page H
  final double height;

  ///new
  const new({
    required this.data,
    required this.quality,
    required this.width,
    required this.height,
  });

  /// copy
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
