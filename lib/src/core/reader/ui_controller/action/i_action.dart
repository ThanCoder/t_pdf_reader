import 'package:t_pdf_reader/src/core/reader/t_pdf_reader.dart';

sealed class IAction {
  const new();

  void zoomIn();
  void zoomOut();

  factory IAction.empty() => EmptyAction();
  factory IAction.attached(StateController controller) =>
      AttachedAction(controller);
}

class AttachedAction extends IAction {
  final StateController _controller;
  const new(this._controller);

  @override
  void zoomIn() {
    _controller.zoomIn();
  }

  @override
  void zoomOut() {
    _controller.zoomOut();
  }
}

class EmptyAction extends IAction {
  @override
  void zoomIn() {
    // TODO: implement zoomIn
  }

  @override
  void zoomOut() {
    // TODO: implement zoomOut
  }
}
