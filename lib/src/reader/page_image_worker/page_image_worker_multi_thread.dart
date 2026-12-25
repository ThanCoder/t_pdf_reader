// ignore_for_file: public_member_api_docs

part of 'i_page_image_worker.dart';

class PageImageWorkerMultiThread extends IPageImageWorker {
  final _worker = PdfMultiWorker.instance.w1;
  // for hight quality
  final _worker2 = PdfMultiWorker.instance.w2;

  int? _pdf1Id;
  int? _pdf2Id;

  new(super.type);

  @override
  Future<void> init() async {
    // await Future.wait([_worker.init(), _worker2.init()]);
    await _worker.init();
    await _worker2.init();
  }

  @override
  Future<Result<bool, String>> open(String path) async {
    // return res.first;
    final w1Res = await _worker.openPdf(.file(File(path)));
    if (w1Res.isErr) {
      return Err(w1Res.unwrapError());
    }
    final w2Res = await _worker2.openPdf(.file(File(path)));
    if (w2Res.isErr) {
      return Err(w2Res.unwrapError());
    }
    _pdf1Id = w1Res.unwrap();
    _pdf2Id = w2Res.unwrap();
    return Ok(true);
  }

  @override
  Future<Result<Uint8List, String>> getImageHighQuality(
    int pageIndex, {
    int targetWidth = 0,
    int targetHeight = 0,
    int quality = 100,
    PageRenderImageType renderImageType = .jpg,
  }) async {
    if (_pdf2Id == null) return Err('_pdf2Id is null');
    return await _worker2.getImage(
      _pdf2Id!,
      pageIndex,
      quality: quality,
      targetHeight: targetHeight,
      targetWidth: targetWidth,
      renderImageType: renderImageType,
    );
  }

  @override
  Future<Result<Uint8List, String>> getImageLowQuality(
    int pageIndex, {
    int targetWidth = 0,
    int targetHeight = 0,
    int quality = 20,
    PageRenderImageType renderImageType = .jpg,
  }) async {
    // print('getImageLowQuality: $pageIndex');
    if (_pdf1Id == null) return Err('_pdf1Id is null');
    return await _worker.getImage(
      _pdf2Id!,
      pageIndex,
      quality: quality,
      targetHeight: targetHeight,
      targetWidth: targetWidth,
      renderImageType: renderImageType,
    );
  }

  @override
  Future<void> close() async {
    if (_pdf1Id != null) {
      await _worker.closePdf(_pdf1Id!);
    }
    if (_pdf2Id != null) {
      await _worker2.closePdf(_pdf2Id!);
    }

    // pdfium.FPDF_DestroyLibrary();
  }

  @override
  Future<Result<List<PageSize>, String>> getAllPageSizes() async {
    if (_pdf1Id == null) return Err('_pdf1Id is null');
    return await _worker.getPages(_pdf1Id!);
  }
}
