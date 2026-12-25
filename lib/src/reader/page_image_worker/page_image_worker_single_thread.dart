// ignore_for_file: public_member_api_docs

part of 'i_page_image_worker.dart';

class PageImageWorkerSingleThread extends IPageImageWorker {
  final _worker = PdfMultiWorker.instance.w1;
  new(super.type);

  int? _pdfId;

  @override
  Future<void> init() async {
    await _worker.init();
  }

  @override
  Future<Result<bool, String>> open(String path) async {
    final res = await _worker.openPdf(.file(File(path)));
    if (res.isErr) {
      return Err(res.unwrapError());
    }
    _pdfId = res.unwrap();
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
    return await _worker.getImage(
      _pdfId!,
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
    if (_pdfId == null) return Err('_pdfId is null');
    return await _worker.getImage(
      _pdfId!,
      pageIndex,
      quality: quality,
      targetHeight: targetHeight,
      targetWidth: targetWidth,
      renderImageType: renderImageType,
    );
  }

  @override
  Future<void> close() async {
    if (_pdfId != null) {
      await _worker.closePdf(_pdfId!);
    }
  }

  @override
  Future<Result<List<PageSize>, String>> getAllPageSizes() async {
    if (_pdfId == null) return Err('_pdfId is null');
    return await _worker.getPages(_pdfId!);
  }
}
