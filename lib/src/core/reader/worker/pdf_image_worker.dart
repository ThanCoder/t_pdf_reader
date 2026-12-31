part of '../t_pdf_reader.dart';

/// worker type
enum PdfImageWorkerType {
  /// single thread
  single,

  /// multi thread
  multiple,
}

/// image worker
abstract class IPdfImageWorker {
  ///new
  const new();

  /// init pdf source
  Future<PdfImageWorkerResp> init(PdfSource source);

  /// close pdf source
  Future<void> close();

  /// get low image
  Future<Uint8List?> getLowImage(
    PageSize page,
    PageRenderImageType renderImageType,
  );

  /// get high image
  Future<Uint8List?> getHighImage(
    PageSize page,
    PageRenderImageType renderImageType,
  );

  /// get single
  factory IPdfImageWorker.single() => SingleThreadImageWorker();
}

/// worker resp
class PdfImageWorkerResp {
  /// is error
  final bool isError;

  /// error message
  final String? msg;

  /// pdf page sizes
  final List<PageSize>? pages;

  /// new
  const new({required this.isError, this.msg, this.pages});

  @override
  String toString() =>
      '''PdfImageWorkerResp(isError: $isError, msg: $msg, pages: $pages)''';
}

/// single thread
class SingleThreadImageWorker extends IPdfImageWorker {
  final _worker = PdfMultiWorker();

  /// new
  new();
  int? _pdfId;

  @override
  Future<Uint8List?> getHighImage(
    PageSize page,
    PageRenderImageType renderImageType,
  ) async {
    if (_pdfId == null) return null;
    final res = await _worker.w1.getImage(
      _pdfId!,
      page.pageIndex,
      quality: 100,
      renderImageType: renderImageType,
      targetHeight: page.height.toInt(),
      targetWidth: page.width.toInt(),
    );
    if (res.isOk) {
      return res.unwrap();
    }
    return null;
  }

  @override
  Future<Uint8List?> getLowImage(
    PageSize page,
    PageRenderImageType renderImageType,
  ) async {
    if (_pdfId == null) return null;
    final res = await _worker.w1.getImage(
      _pdfId!,
      page.pageIndex,
      quality: 20,
      renderImageType: renderImageType,
      targetHeight: page.height.toInt(),
      targetWidth: page.width.toInt(),
    );
    if (res.isOk) {
      return res.unwrap();
    }
    return null;
  }

  @override
  Future<void> close() async {
    if (_pdfId != null) {
      await _worker.w1.closePdf(_pdfId!);
      _pdfId = null;
    }
  }

  @override
  Future<PdfImageWorkerResp> init(PdfSource source) async {
    await _worker.w1.init();
    final res = await _worker.w1.openPdf(source);

    if (res.isErr) {
      return .new(isError: true, msg: res.unwrapError());
    }

    _pdfId = res.unwrap();
    final pRes = await _worker.w1.getPages(_pdfId!);
    if (pRes.isErr) {
      if (res.isErr) {
        return .new(isError: true, msg: pRes.unwrapError());
      }
    }

    return .new(isError: false, pages: pRes.unwrap());
  }
}
