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

class TPdfController {
  final _con = StreamController<TPdfControllerEv>.broadcast();

  /// reader `attach` or `detach`
  Stream<TPdfControllerEv> get event => _con.stream;

  IAction _action = .empty();
  IAction get action => _action;

  void _attach(StateController controller) {
    _action = .attached(controller);
    _con.add(const Attached());
  }

  Future<void> dispose() async {
    _con.add(const Detached());
  }
}
