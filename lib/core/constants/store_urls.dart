import 'package:flutter/foundation.dart';

abstract final class StoreUrls {
  static const android =
      'https://play.google.com/store/apps/details?id=studio.ltm.babejigiminidegi';
  static const ios =
      'https://play.google.com/store/apps/details?id=studio.ltm.babejigiminidegi';

  static String current() {
    if (defaultTargetPlatform == TargetPlatform.iOS) return ios;
    return android;
  }

  static String platformName() {
    if (defaultTargetPlatform == TargetPlatform.iOS) return 'ios';
    return 'android';
  }
}
