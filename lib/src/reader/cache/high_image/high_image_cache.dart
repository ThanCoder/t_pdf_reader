// ignore_for_file: public_member_api_docs

import 'package:flutter/foundation.dart';

class HighImageCache {
  int maxCount = 200;
  int maxBytes = 100 * 1024 * 1024;
  double width = 0;
  double height = 0;

  final Map<int, Uint8List> cache = {};

  void clear() {
    cache.clear();
  }
}
