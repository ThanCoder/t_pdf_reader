import 'dart:async';

import 'package:t_pdf_reader/src/core/reader/scrollbar/pdf_scrollbar_config.dart';
import 'package:t_pdf_reader/src/core/reader/t_pdf_reader.dart';

part 'ui_action.dart';
part 'empty_action.dart';

/// interface
sealed class IAction {
  const new();

  /// set ui scrollbar config
  void setScrollbarConfig(PdfScrollbarConfig config) {
    addEvent(.setScrollbarConfig(config));
  }

  /// add multi events
  void addEvent(TPdfControllerEvent event);

  factory IAction.empty() => EmptyAction();
  factory IAction.uiAction(StreamController<TPdfControllerEvent> action) =>
      UiAction(action);
}
