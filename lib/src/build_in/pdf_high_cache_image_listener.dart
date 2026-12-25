// ignore_for_file: public_member_api_docs

import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/src/core/utils.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

class PdfHighCacheImageListener extends StatefulWidget {
  const new({super.key, required this.controller, this.onTap});
  final TPdfController controller;
  final void Function()? onTap;

  @override
  State<PdfHighCacheImageListener> createState() =>
      _PdfHighCacheImageListenerState();
}

class _PdfHighCacheImageListenerState extends State<PdfHighCacheImageListener> {
  @override
  Widget build(BuildContext context) {
    final col = Theme.of(context).colorScheme;
    return StreamBuilder(
      stream: widget.controller.cache.highImageCache.event,
      builder: (context, asyncSnapshot) {
        return InkWell(
          onTap: widget.onTap ?? showClearCacheDialog,
          child: Container(
            padding: .symmetric(vertical: 6, horizontal: 8),
            decoration: BoxDecoration(
              color: col.surfaceContainerHigh,
              borderRadius: .circular(15),
            ),
            child: Text(
              '${widget.controller.cache.highImageCache.count}/${widget.controller.cache.highImageCache.size.fileSizeLabel(asFixed: 1)}',

              style: TextStyle(color: col.onSurface, fontWeight: .w600),
            ),
          ),
        );
      },
    );
  }

  void showClearCacheDialog() {
    final col = Theme.of(context).colorScheme;
    showDialog(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        content: Text('Want to Clear High Image Cache!'),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: col.surfaceContainer,
              foregroundColor: col.onSurface,
            ),
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Close'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: col.errorContainer,
              foregroundColor: col.onErrorContainer,
            ),
            onPressed: () {
              Navigator.pop(context);
              widget.controller.cache.highImageCache.clearAll();
            },
            child: Text('Clear Cache'),
          ),
        ],
      ),
    );
  }
}
