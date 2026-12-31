// ignore_for_file: public_member_api_docs

import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

class PdfVisiableCachedPageView extends StatelessWidget {
  const PdfVisiableCachedPageView({super.key, required this.controller});
  final TPdfController controller;

  @override
  Widget build(BuildContext context) {
    final col = Theme.of(context).colorScheme;
    return StreamBuilder(
      stream: controller.stream.visiablePagePreloadCountChanged,
      builder: (context, asyncSnapshot) {
        return Container(
          padding: .symmetric(vertical: 4, horizontal: 6),
          decoration: BoxDecoration(
            color: col.surfaceContainerHigh,
            borderRadius: .circular(15),
          ),
          child: Text(
            'Cached: ${controller.state.visiableCachedPagesCount}',
            style: TextStyle(color: col.onSurface, fontWeight: .w600),
          ),
        );
      },
    );
  }
}
