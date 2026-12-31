// ignore_for_file: public_member_api_docs
import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

class PdfZoomIn extends StatelessWidget {
  const PdfZoomIn({super.key, required this.controller});
  final TPdfController controller;

  @override
  Widget build(BuildContext context) {
    final col = Theme.of(context).colorScheme;
    return IconButton(
      style: IconButton.styleFrom(
        backgroundColor: col.surfaceContainerHigh,
        foregroundColor: col.onSurface,
      ),
      onPressed: () {
        controller.action.addEvent(.zoomIn());
      },
      icon: Icon(Icons.zoom_in),
    );
  }
}
