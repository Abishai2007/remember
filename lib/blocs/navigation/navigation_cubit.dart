import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logging/logging.dart';
import 'package:share_handler/share_handler.dart';

import '../../paths/paths.dart';

class NavigationCubit extends Cubit<AppRoutePath> {
  static final _log = Logger('NavigationCubit');
  static final urlRegex = RegExp(r'^https:\/\/web\.remem\.me(\/\S*)?$');

  StreamSubscription? _sharingIntentSubscription;

  // propagates to inner widget state
  final _propagateController = StreamController<AppRoutePath>.broadcast();

  NavigationCubit() : super(StartBasePath()) {
    // For sharing or opening urls/text coming from outside the app while the app is in the memory
    // intent format: ShareMedia://dataUrl=ShareKey#text
    if (!kIsWeb) {
      final handler = ShareHandlerPlatform.instance;
      _sharingIntentSubscription =
          handler.sharedMediaStream.listen((SharedMedia media) {
        _log.fine('Shared text received when app in memory: ${media.content}');
        if (media.content != null && !urlRegex.hasMatch(media.content!)) {
          go(HomeCreatePath(data: media.content));
        }
      }, onError: (err) {
        debugPrint("$err");
      });

      // For sharing or opening urls/text coming from outside the app while the app is closed
      handler.getInitialSharedMedia().then((SharedMedia? media) {
        if (media != null) {
          _log.fine('Shared text received when app closed: ${media.content}');
          if (media.content != null && !urlRegex.hasMatch(media.content!)) {
            go(HomeCreatePath(data: media.content));
          }
        }
      });
    }
  }

  Stream<AppRoutePath> get propagateStream => _propagateController.stream;

  void go(AppRoutePath path, {bool propagates = false}) {
    final currentState = state;
    _log.info('NavigationCubit.go() called - from: ${currentState.runtimeType} to: ${path.runtimeType}, propagates: $propagates, timestamp: ${DateTime.now().millisecondsSinceEpoch}');
    
    if (propagates) {
      _log.info('Propagating to inner state: ${path.runtimeType}');
      _propagateController.add(path);
    }
    
    _log.info('Emitting navigation state: ${path.runtimeType}');
    emit(path);
    
    // Schedule a verification that the state actually changed
    Future.delayed(Duration(milliseconds: 10), () {
      final newState = state;
      if (newState.runtimeType == path.runtimeType) {
        _log.info('Navigation successful - state is now: ${newState.runtimeType}');
      } else {
        _log.warning('Navigation may have failed - expected: ${path.runtimeType}, actual: ${newState.runtimeType}');
      }
    });
  }

  void goHome() {
    go(HomePath());
  }

  @override
  Future<void> close() {
    _sharingIntentSubscription?.cancel();
    return super.close();
  }
}
