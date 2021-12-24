import 'package:repository/repository.dart';

class RatingService {
  static final RatingService _instance = RatingService._internal();

  factory RatingService() {
    return _instance;
  }

  RatingService._internal();

  bool isReadyForRating() {
    final count = Settings().getInt(Settings.RATING_COUNT);
    print('RatingService.isReadyForRating.count=$count');
    return count != null && count == 0;
  }

  void countTillRating() {
    final count = Settings().getInt(Settings.RATING_COUNT) ?? 10;
    if(count > 0) {
      Settings().putInt(Settings.RATING_COUNT, count - 1);
    }
  }

  void postponeRating() {
    Settings().putInt(Settings.RATING_COUNT, 5);
  }

  void markRatingDone() {
    Settings().putInt(Settings.RATING_COUNT, -1);
  }

}
