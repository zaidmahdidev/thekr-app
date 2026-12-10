import 'package:flutter_test/flutter_test.dart';
import 'package:thekr_app/core/utils/constants/app_constants.dart';

void main() {
  tearDown(() {
    AppConstants.appVersion = '';
    AppConstants.buildNumber = '';
  });

  test('the version is shown with its build number', () {
    AppConstants.appVersion = '1.4.0';
    AppConstants.buildNumber = '66';
    expect(AppConstants.versionLabel, '1.4.0 (66)');
  });

  test('without a build number only the version is shown', () {
    AppConstants.appVersion = '1.4.0';
    expect(AppConstants.versionLabel, '1.4.0');
  });
}
