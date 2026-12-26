// ignore_for_file: public_member_api_docs
import 'dart:typed_data';

import 'package:image/image.dart' as img;

extension SizeLabelIntExt on int {
  String fileSizeLabel({int asFixed = 2}) {
    return toDouble().fileSizeLabel(asFixed: asFixed);
  }
}

extension SizeLabelDoubleExt on double {
  String fileSizeLabel({int asFixed = 2}) {
    String res = '';
    int pow = 1024;
    final labels = ['byte', 'KB', 'MB', 'GB', 'TB'];
    int i = 0;
    double size = this;
    while (size > pow) {
      size /= pow;
      i++;
    }

    res = '${size.toStringAsFixed(asFixed)} ${labels[i]}';

    return res;
  }
}

Uint8List? compressImage(Uint8List bytes, {int quality = 20}) {
  final image = img.decodeImage(bytes);

  if (image == null) return null;

  final compressed = img.encodeJpg(image, quality: quality);

  return Uint8List.fromList(compressed);
}
