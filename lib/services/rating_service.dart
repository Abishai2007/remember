import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:repository/repository.dart';
import 'package:store_checker/store_checker.dart';

class RatingService {
  static final RatingService _instance = RatingService._internal();
  Future<Source> _installationSource;

  factory RatingService() {
    return _instance;
  }

  RatingService._internal() : _installationSource = StoreChecker.getSource;

  bool isReadyForRating() {
    final count = Settings().getInt(Settings.RATING_COUNT);
    debugPrint('RatingService.isReadyForRating.count=$count');
    return count == 0;
  }

  Future<void> countDownToRating() async {
    final count = Settings().getInt(Settings.RATING_COUNT) ?? 40;
    if (await isRatable() && count > 0) {
      await Settings().putInt(Settings.RATING_COUNT, count - 1);
    }
  }

  Future<void> postponeRating() async {
    await Settings().putInt(Settings.RATING_COUNT, 20);
  }

  Future<void> markRatingDone() async {
    await Settings().putInt(Settings.RATING_COUNT, -1);
  }

  Future<bool> isRatable() async {
    return [
      Source.IS_INSTALLED_FROM_AMAZON_APP_STORE,
      Source.IS_INSTALLED_FROM_APP_STORE,
      Source.IS_INSTALLED_FROM_PLAY_STORE,
    ].contains(await _installationSource);
  }

  Future<Uri> uriStore() async {
    Source source = await _installationSource;
    switch (source) {
      case Source.IS_INSTALLED_FROM_HUAWEI_APP_GALLERY:
        return Uri.parse('https://appgallery.huawei.com/app/C107457387');
      case Source.IS_INSTALLED_FROM_AMAZON_APP_STORE:
        return Uri.parse('amzn://apps/android?p=me.remem.app');
      case Source.IS_INSTALLED_FROM_APP_STORE:
        return Uri.parse('https://apps.apple.com/app/id1600128209');
      case Source.IS_INSTALLED_FROM_PLAY_STORE:
        return Uri.parse('market://details?id=me.remem.app');
      default:
        throw MessageException({
          'messages': ['No URI to $source available.']
        });
    }
  }
}
