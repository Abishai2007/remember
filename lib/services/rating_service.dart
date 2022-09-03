import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:repository/repository.dart';

class RatingService {
  static final RatingService _instance = RatingService._internal();

  factory RatingService() {
    return _instance;
  }

  RatingService._internal();

  bool isReadyForRating() {
    final count = Settings().getInt(Settings.RATING_COUNT);
    debugPrint('RatingService.isReadyForRating.count=$count');
    return count == 0;
  }

  Future<void> countDownToRating() async {
    final count = Settings().getInt(Settings.RATING_COUNT) ?? 10; //40;
    if(!kIsWeb /* && Platform.isIOS */ && count > 0) {
      await Settings().putInt(Settings.RATING_COUNT, count - 1);
    }
  }

  Future<void> postponeRating() async {
    await Settings().putInt(Settings.RATING_COUNT, 20);
  }

  Future<void> markRatingDone() async {
    await Settings().putInt(Settings.RATING_COUNT, -1);
  }

}
