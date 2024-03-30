import 'flavor.dart';

class AppConfig {
  static Flavor appFlavor = Flavor.test;

  static String get googleId {
    switch (appFlavor) {
      case Flavor.test:
        return 'me.remem.app';
      case Flavor.prod:
        return 'org.bible.remember_me';
    }
  }
}
