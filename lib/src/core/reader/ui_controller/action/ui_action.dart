part of 'i_action.dart';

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
