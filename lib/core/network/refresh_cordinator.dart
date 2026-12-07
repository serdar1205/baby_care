import 'dart:async';

class RefreshCoordinator {
  Completer<bool>? _refreshCompleter;

  bool get isRefreshing => _refreshCompleter != null;

  Future<bool> wait() => _refreshCompleter?.future ?? Future.value(false);

  Completer<bool> start() {
    _refreshCompleter ??= Completer<bool>();
    return _refreshCompleter!;
  }

  void finish(bool ok) {
    final c = _refreshCompleter;
    _refreshCompleter = null;
    if (c != null && !c.isCompleted) c.complete(ok);
  }
}
