import 'package:t_pdf_reader/src/core/reader/cache/pdf_page_cache.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

/// interface
sealed class ICache {
  const new();

  /// low cache
  PageCache get lowImageCache;

  /// high cache
  PageCache get highImageCache;

  factory ICache.empty() => const EmptyCache();
  factory ICache.uiCache(StateController controller) => UiCache(controller);
}

/// ui cache
class UiCache extends ICache {
  final StateController _controller;

  /// new
  const new(this._controller);
  @override
  PageCache get highImageCache => .new(
    add: _controller.highImageCache.event.add,
    remove: _controller.highImageCache.event.remove,
    removeAll: _controller.highImageCache.event.removeAll,
    size: _controller.highImageCache.size,
    count: _controller.highImageCache.count,
    clearAll: _controller.highImageCache.clearAll,
  );

  @override
  PageCache get lowImageCache => .new(
    add: _controller.lowImageCache.event.add,
    remove: _controller.lowImageCache.event.remove,
    removeAll: _controller.lowImageCache.event.removeAll,
    size: _controller.lowImageCache.size,
    count: _controller.lowImageCache.count,
    clearAll: _controller.lowImageCache.clearAll,
  );
}

/// ui empty cache
class EmptyCache extends ICache {
  /// ui empty cache
  const new();

  @override
  PageCache get highImageCache => .empty();

  @override
  PageCache get lowImageCache => .empty();
}

/// ui pdf page cache
class PageCache {
  /// ui pdf page cache
  const new({
    required this.add,
    required this.remove,
    required this.removeAll,
    required this.size,
    required this.count,
    required this.clearAll,
  });

  /// listen add
  final Stream<CacheAdd> add;

  /// listen remove
  final Stream<CacheRemove> remove;

  /// listen removeAll
  final Stream<CacheRemoveAll> removeAll;

  /// cache size
  final int size;

  /// cache count
  final int count;

  /// ui send clearAll
  final void Function() clearAll;

  /// Empty state
  factory PageCache.empty() {
    return PageCache(
      add: const Stream<CacheAdd>.empty(),
      remove: const Stream<CacheRemove>.empty(),
      removeAll: const Stream<CacheRemoveAll>.empty(),
      size: 0,
      count: 0,
      clearAll: () {},
    );
  }
}
