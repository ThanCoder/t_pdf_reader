part of '../t_pdf_reader.dart';

sealed class TPdfControllerEv {
  const new();

  bool get isAttached => this is Attached;
  bool get isDetached => this is Detached;
}

class Attached extends TPdfControllerEv {
  const new();
}

class Detached extends TPdfControllerEv {
  const new();
}

extension TPdfControllerEvX on Stream<TPdfControllerEv> {
  Stream<T> whereType<T extends TPdfControllerEv>() =>
      where((e) => e is T).cast<T>();

  Stream<Attached> get attached => whereType<Attached>();
  Stream<Detached> get detached => whereType<Detached>();
}

/// ui controller
class TPdfController {
  final _con = StreamController<TPdfControllerEv>.broadcast();

  /// reader `attach` or `detach`
  Stream<TPdfControllerEv> get event => _con.stream;
  bool _isAttached = false;
  bool get isAttached => _isAttached;

  IAction _action = .empty();
  IAction get action => _action;
  ICache _cache = .empty();
  ICache get cache => _cache;

  void _attach(StateController controller) {
    _action = .attached(controller);
    _cache = .uiCache(controller);
    _isAttached = true;
    _con.add(const Attached());
  }

  Future<void> dispose() async {
    _isAttached = false;
    _con.add(const Detached());
  }
}
