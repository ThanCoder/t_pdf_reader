import 'dart:async';

import 'package:t_pdf_reader/src/core/reader/t_pdf_reader.dart';

sealed class IAction {
  const new();

  void addEvent(TPdfControllerEvent event);

  factory IAction.empty() => EmptyAction();
  factory IAction.uiAction(StreamController<TPdfControllerEvent> action) =>
      AttachedAction(action);
}

class AttachedAction extends IAction {
  final StreamController<TPdfControllerEvent> _action;
  const new(this._action);

  @override
  void addEvent(TPdfControllerEvent event) {
    _action.add(event);
  }
}

class EmptyAction extends IAction {
  const new();

  @override
  void addEvent(TPdfControllerEvent event) {
    // TODO: implement addEvent
  }
}
