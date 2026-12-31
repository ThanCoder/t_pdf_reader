// ignore_for_file: public_member_api_docs

part of '../t_pdf_reader.dart';

class PdfPageItem extends StatefulWidget {
  const new({
    super.key,
    required this.controller,
    required this.page,
    required this.uiBuilder,
  });
  final PageSize page;
  final StateController controller;
  final TPdfUiBuilder uiBuilder;

  @override
  State<PdfPageItem> createState() => _PdfPageItemState();
}

class _PdfPageItemState extends State<PdfPageItem> {
  PageImage? _image;

  ImageRequest? _lowRequest;
  ImageRequest? _highRequest;
  StreamSubscription? _sub;

  @override
  void initState() {
    super.initState();
    _sub = widget.controller.events.listen((e) {
      if (e.isScreenSizeChanged) {
        _load();
        return;
      }
      if (e.hasScrollbarDragEnd) {
        _load();
        return;
      }
      if (e.isZoomChanged) {
        _load();
        return;
      }
    });
    // scroll ဆွဲနေရင် ရပ်တန့်ထားမယ်
    if (!widget.controller.state.scrollDragging) {
      _load();
    }
  }

  @override
  void dispose() {
    _lowRequest?.release();
    _highRequest?.release();
    _sub?.cancel();
    // print('[dispose item]: $page');
    super.dispose();
  }

  double get w => widget.page.width;
  double get h => widget.page.height - 30;
  PageSize get page => widget.page.copyWith(width: w, height: h);
  PageImage? get lowCache =>
      widget.controller.lowImageCache.getCacheOrNull(page);

  void setLowCache(PageImage img) {
    widget.controller.lowImageCache.add(page, img);
  }

  Future<void> _load() async {
    // Low image
    final lowRequest = widget.controller.requestImage(page, .low, priority: 0);

    _lowRequest = lowRequest;

    final low = await lowRequest.future;

    if (!mounted) return;

    if (low != null) {
      setState(() => _image = low);
    }

    // High image
    final highRequest = widget.controller.requestImage(
      page,
      .high,
      priority: 10,
    );

    _highRequest = highRequest;

    final high = await highRequest.future;

    if (!mounted) return;

    if (high != null) {
      setState(() => _image = high);
      final c = lowCache;
      if (c != null) {
        if (c.width == high.width && c.height == high.height) return;
        final bytes = compressImage(high.data);
        setLowCache(high.copyWith(quality: .low, data: bytes));
      } else {
        final bytes = compressImage(high.data);
        setLowCache(high.copyWith(quality: .low, data: bytes));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final footer = widget.uiBuilder.widgetBuilder.footerBuilder;

    return Column(
      children: [
        Expanded(child: _imgWidget),
        if (footer != null)
          footer(
            context,
            .new(
              pageIndex: widget.page.pageIndex,
              quality: _image?.quality,
              itemSpacing: widget.controller.state.pageState.itemSpacing,
              width: widget.page.width,
              renderImageType: _image?.renderImageType,
            ),
          ),
      ],
    );
  }

  Widget get _imgWidget {
    final img = _image ?? lowCache;
    if (img == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return SizedBox(
      width: w,
      height: h,
      child: Image.memory(
        _image!.data,
        fit: widget.controller.state.pdfRenderPageItemBoxFit,
        gaplessPlayback: true,
        width: w,
        height: h,
      ),
    );
  }
}

/*
Container(
          color: Colors.white,
          width: w,
          height: widget.controller.state.pageState.itemSpacing,
          child: Row(
            mainAxisAlignment: .center,
            children: [
              Expanded(
                child: Center(
                  child: Text(
                    'Quality: ${_image?.quality.name}- Page: ${widget.page.pageIndex + 1}',
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: TextStyle(
                      fontWeight: .bold,
                      fontSize: 16,
                      color: Colors.red,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
*/
