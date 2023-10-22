import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:remem_me/routers/routers.dart';
import 'package:share_handler/share_handler.dart';

class NavigationCubit extends Cubit<AppRoutePath> {
  StreamSubscription? _sharingIntentSubscription;
  SharedMedia? media;

  NavigationCubit() : super(HomePath()) {
    // For sharing or opening urls/text coming from outside the app while the app is in the memory
    // intent format: ShareMedia://dataUrl=ShareKey#text
    if (!kIsWeb) {
      final handler = ShareHandlerPlatform.instance;
      _sharingIntentSubscription =
          handler.sharedMediaStream.listen((SharedMedia media) {
        debugPrint('Text received when app in memory: ${media.content}');
        go(HomePath(activity: HomeActivity.add, data: media.content));
      }, onError: (err) {
        debugPrint("$err");
      });

      // For sharing or opening urls/text coming from outside the app while the app is closed
      handler.getInitialSharedMedia().then((SharedMedia? media) {
        if (media != null) {
          debugPrint('Text received when app closed: ${media.content}');
          go(HomePath(activity: HomeActivity.add, data: media.content));
        }
      });
    }
  }

  void go(AppRoutePath path) {
    emit(path);
  }

  @override
  Future<void> close() {
    _sharingIntentSubscription?.cancel();
    return super.close();
  }
}
