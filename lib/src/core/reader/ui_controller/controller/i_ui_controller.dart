part of '../../t_pdf_reader.dart';

/// ui controller interface
sealed class IUiController {
  final _con = StreamController<TPdfControllerEvent>.broadcast();

  /// reader `attach` or `detach`
  Stream<TPdfControllerEvent> get event => _con.stream;

  /// reader attached
  Stream<Attached> get attached => event.attached;

  bool _isAttached = false;

  /// reader attached
  bool get isAttached => _isAttached;

  IAction _action = .empty();

  /// ui action
  IAction get action => _action;
  ICache _cache = .empty();

  /// ui cache controller
  ICache get cache => _cache;
  IState _state = .empty();

  /// ui state
  IState get state => _state;
  IStream _stream = .empty();

  /// ui stream listener
  IStream get stream => _stream;

  void _attach(StateController controller) {
    _action = .uiAction(_con);
    _cache = .uiCache(controller);
    _state = .uiState(controller);
    _stream = .uiStream(controller);
    _isAttached = true;
    _con.add(const Attached());
  }

  /// dispose ui controller
  Future<void> dispose() async {
    _isAttached = false;
    _con.add(const Detached());
  }
}
