import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/models/box.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:share_handler/share_handler.dart';

import '../blocs.dart';

class NavigationCubit extends Cubit<AppRoutePath> {
  StreamSubscription? _sharingIntentSubscription;
  VerseBox? _lastHomeBox;
  // propagates to inner widget state
  late final _propagateController = StreamController<AppRoutePath>.broadcast();

  NavigationCubit() : super(HomePath(VerseBox.ALL)) {
    // For sharing or opening urls/text coming from outside the app while the app is in the memory
    // intent format: ShareMedia://dataUrl=ShareKey#text
    if (!kIsWeb) {
      final handler = ShareHandlerPlatform.instance;
      _sharingIntentSubscription =
          handler.sharedMediaStream.listen((SharedMedia media) {
        debugPrint('Text received when app in memory: ${media.content}');
        go(HomePath(
            state is HomePath && (state as HomePath).box == VerseBox.ALL
                ? VerseBox.ALL
                : VerseBox.NEW,
            activity: HomeActivity.add,
            data: media.content));
      }, onError: (err) {
        debugPrint("$err");
      });

      // For sharing or opening urls/text coming from outside the app while the app is closed
      handler.getInitialSharedMedia().then((SharedMedia? media) {
        if (media != null) {
          debugPrint('Text received when app closed: ${media.content}');
          go(HomePath(VerseBox.NEW,
              activity: HomeActivity.add, data: media.content));
        }
      });
    }
  }

  Stream<AppRoutePath> get propagateStream => _propagateController.stream;

  void go(AppRoutePath path, {bool propagates = false}) {
    if (path is HomePath) _lastHomeBox = path.box;
    if (propagates) _propagateController.add(path);
    emit(path);
  }

  void goHome() async {
    go(HomePath(_currentBox()));
  }

  void updateHomeFlashcard({
    VerseBox? box,
    int? id,
    HomeActivity? activity,
    String? data,
    List<String> nullValues = const [],
  }) {
    final path = state;
    if (path is HomeFlashcardPath) {
      go(path.copyWith(
          box: box,
          id: id,
          activity: activity,
          data: data,
          nullValues: nullValues));
    }
  }

  void updateHomeBox(TabState tab) {
    final path = state;
    if (path is HomePath) {
      if (!tab.isBoxed) {
        go(path.copyWith(box: VerseBox.ALL));
      } else {
        go(path.copyWith(box: tab.box));
      }
    }
  }

  @override
  Future<void> close() {
    _sharingIntentSubscription?.cancel();
    return super.close();
  }

  VerseBox _currentBox() {
    if (state is HomePath) {
      return (state as HomePath).box; // RETURN
    } else if (_lastHomeBox != null) {
      return _lastHomeBox!; // RETURN
    }
    return VerseBox.NEW;
  }
}
