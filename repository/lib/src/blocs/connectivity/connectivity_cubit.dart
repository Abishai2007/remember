import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';

class ConnectivityCubit extends Cubit<ConnectivityResult>
    with WidgetsBindingObserver {
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final Connectivity _connectivity = Connectivity();

  ConnectivityCubit() : super(ConnectivityResult.none) {
    WidgetsBinding.instance.addObserver(this);
    _startListening();
  }

  void _startListening() {
    _connectivity.checkConnectivity().then((result) {
      if (!isClosed) emit(result.first);
    });
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      if (!isClosed) emit(result.first);
    });
  }

  void _stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _stopListening();
        break;
      case AppLifecycleState.resumed:
        if (_subscription == null) {
          _startListening();
        }
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  Future<void> close() async {
    WidgetsBinding.instance.removeObserver(this);
    _stopListening();
    return super.close();
  }
}
