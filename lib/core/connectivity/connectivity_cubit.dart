import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit that tracks internet connectivity and emits [true] when connected,
/// [false] when disconnected.
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._connectivity) : super(true) {
    _subscription = _connectivity.onConnectivityChanged.listen(_onChange);
    _checkInitial();
  }

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> _checkInitial() async {
    final result = await _connectivity.checkConnectivity();
    emit(_hasConnection(result));
  }

  void _onChange(List<ConnectivityResult> result) {
    emit(_hasConnection(result));
  }

  static bool _hasConnection(List<ConnectivityResult> result) {
    if (result.isEmpty) return false;
    if (result.length == 1 && result.single == ConnectivityResult.none) {
      return false;
    }
    return true;
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
