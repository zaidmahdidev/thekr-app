import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:thekr_app/core/services/prayer_service.dart';

void main() {
  test('the position is asked with an accuracy that can use the GPS', () {
    // `low` and `lowest` ask only cell towers and Wi-Fi, which needs the
    // internet: a new user without internet got no position at all.
    const needsInternet = [LocationAccuracy.lowest, LocationAccuracy.low];
    expect(
      needsInternet.contains(PrayerService.readingSettings.accuracy),
      false,
    );
  });

  test('the reading gives up after a minute, not never', () {
    expect(PrayerService.readingSettings.timeLimit, const Duration(seconds: 60));
  });
}
