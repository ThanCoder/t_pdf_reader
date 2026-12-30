import 'package:material_ui/material_ui.dart';
import 'package:t_pdf_reader/t_pdf_reader.dart';

/// scrollbar
class PdfScrollbarToggler extends StatelessWidget {
  /// new
  const new({super.key, required this.controller, this.onClicked});

  /// controller
  final TPdfController controller;

  ///fun
  final void Function()? onClicked;

  @override
  Widget build(BuildContext context) {
    ColorScheme col = Theme.of(context).colorScheme;
    return StreamBuilder(
      stream: controller.stream.pdfScrollbarConfigChanged,
      builder: (context, asyncSnapshot) {
        return IconButton(
          style: IconButton.styleFrom(
            backgroundColor: controller.state.scrollbarConfig.enable
                ? col.primaryContainer
                : col.surfaceContainerHighest,
            foregroundColor: col.onSurface,
          ),
          icon: Icon(
            controller.state.scrollbarConfig.enable
                ? Icons.swap_vert
                : Icons.swap_vert_outlined,
          ),
          onPressed: () {
            if (onClicked != null) {
              onClicked?.call();
              return;
            }
            controller.action.addEvent(
              .setScrollbarConfig(
                controller.state.scrollbarConfig.copyWith(
                  enable: !controller.state.scrollbarConfig.enable,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
