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
    return count != null && count == 0;
  }

  void countTillRating() {
    final count = Settings().getInt(Settings.RATING_COUNT) ?? 50;
    if(count > 0) {
      Settings().putInt(Settings.RATING_COUNT, count - 1);
    }
  }

  void postponeRating() {
    Settings().putInt(Settings.RATING_COUNT, 20);
  }

  void markRatingDone() {
    Settings().putInt(Settings.RATING_COUNT, -1);
  }

}
