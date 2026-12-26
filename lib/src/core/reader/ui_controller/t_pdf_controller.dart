part of '../t_pdf_reader.dart';

/// ui controller
class TPdfController {
  final _con = StreamController<TPdfControllerEvent>.broadcast();

  /// reader `attach` or `detach`
  Stream<TPdfControllerEvent> get event => _con.stream;
  bool _isAttached = false;
  bool get isAttached => _isAttached;

  IAction _action = .empty();
  IAction get action => _action;
  ICache _cache = .empty();
  ICache get cache => _cache;
  IState _state = .empty();
  IState get state => _state;
  IStream _stream = .empty();
  IStream get stream => _stream;

  void _attach(StateController controller) {
    _action = .uiAction(_con);
    _cache = .uiCache(controller);
    _state = .uiState(controller);
    _stream = .uiStream(controller);
    _isAttached = true;
    _con.add(const Attached());
  }

  Future<void> dispose() async {
    _isAttached = false;
    _con.add(const Detached());
  }
}
