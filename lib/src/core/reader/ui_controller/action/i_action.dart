import 'dart:async';

import 'package:t_pdf_reader/src/core/reader/t_pdf_reader.dart';

part 'empty_action.dart';

/// interface
sealed class IAction {
  const new();

  /// add multi events
  void addEvent(TPdfControllerEvent event);

  factory IAction.empty() => EmptyAction();
  factory IAction.uiAction(StreamController<TPdfControllerEvent> action) =>
      UiAction(action);
}
/// ui action
class UiAction extends IAction {
  final StreamController<TPdfControllerEvent> _action;
  /// new
  const new(this._action);

  @override
  void addEvent(TPdfControllerEvent event) {
    _action.add(event);
  }
}
