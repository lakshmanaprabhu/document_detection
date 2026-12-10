// Runs on a device or simulator, from example/:
//   flutter test integration_test
// On an iOS simulator, add --dart-define=IOS_SIMULATOR=true to also check
// that the native side answers.
//
// Scanning itself needs a person at the camera, so these tests only check
// that the plugin is registered and that its native side answers.

import 'dart:io';

import 'package:document_detection/document_detection.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Passed with --dart-define when running on an iOS simulator, which has no
/// camera.
const bool isIosSimulator = bool.fromEnvironment('IOS_SIMULATOR');

Matcher throwsCode(String code) =>
    throwsA(isA<PlatformException>().having((e) => e.code, 'code', code));

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('an empty path is rejected with invalid_argument', (_) async {
    await expectLater(
      DocumentDetection().scanDocument(''),
      throwsCode('invalid_argument'),
    );
  });

  testWidgets(
    'the native iOS scanner reports camera_unavailable on a simulator',
    (_) async {
      await expectLater(
        DocumentDetection().scanDocument('${Directory.systemTemp.path}/a.jpg'),
        throwsCode('camera_unavailable'),
      );
    },
    // On a real device this would open the camera and wait for a person.
    skip: !(isIosSimulator && Platform.isIOS),
  );
}
