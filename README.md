# document_detection

[![pub package](https://img.shields.io/pub/v/document_detection.svg)](https://pub.dev/packages/document_detection)
[![pub points](https://img.shields.io/pub/points/document_detection?logo=dart)](https://pub.dev/packages/document_detection/score)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://github.com/lakshmanaprabhu/document_detection/blob/main/LICENSE)

A Flutter plugin that scans a document from the camera or the photo library, finds its edges automatically, and saves a cropped, perspective-corrected JPEG to a path you choose.

The whole API is two methods:

```dart
final saved = await DocumentDetection().scanDocument(path);    // camera
final saved = await DocumentDetection().openFromGallery(path); // photo library
```

## Contents

- [Platform support](#platform-support)
- [Installation](#installation)
- [Quick start](#quick-start)
- [What the user sees](#what-the-user-sees)
- [Handling the result](#handling-the-result)
- [Errors](#errors)
- [Recipes](#recipes)
- [Testing your app](#testing-your-app)
- [Troubleshooting](#troubleshooting)
- [Limitations](#limitations)
- [Credits and licence](#credits-and-licence)

## Platform support

| | Android | iOS |
|---|---|---|
| Scanner | [Google ML Kit document scanner](https://developers.google.com/ml-kit/vision/doc-scanner) | [WeScan](https://github.com/WeTransfer/WeScan) 3.0.0, built into the plugin |
| Minimum | Android 5.0 (API 21), with Google Play services | iOS 15.0 (Swift Package Manager) or 15.5 (CocoaPods) |
| Camera permission | Not needed: the scanner runs in Google Play services | Needed: add `NSCameraUsageDescription` (see below) |
| Photo library permission | Not needed | Not needed: the system picker runs outside your app |

Web, macOS, Windows and Linux are not supported.

## Installation

```sh
flutter pub add document_detection
```

### iOS

Add a camera usage description to `ios/Runner/Info.plist`. Without it, iOS ends the app the moment the camera opens:

```xml
<key>NSCameraUsageDescription</key>
<string>The camera is used to scan documents.</string>
```

Set your app's iOS deployment target to at least 15.0, or 15.5 if the app still uses CocoaPods. The plugin works with both Swift Package Manager and CocoaPods, and needs no Podfile changes.

### Android

Nothing to set up. Your app's `minSdk` must be at least 21, which Flutter's default already meets. The device needs Google Play services.

## Quick start

```dart
import 'package:document_detection/document_detection.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart'; // or any way to get a folder

final documentDetection = DocumentDetection();

/// Scans a document and returns the saved file's path, or null if the
/// user cancelled.
Future<String?> scan() async {
  final dir = await getApplicationDocumentsDirectory();
  final saveTo =
      '${dir.path}/scans/${DateTime.now().millisecondsSinceEpoch}.jpg';

  try {
    final saved = await documentDetection.scanDocument(saveTo);
    return saved ? saveTo : null;
  } on PlatformException catch (e) {
    // e.code tells you what went wrong: see "Errors".
    debugPrint('Scan failed: ${e.code} ${e.message}');
    return null;
  }
}
```

`path_provider` is only used here to find a folder; the plugin itself does not depend on it.

## What the user sees

### `scanDocument(saveTo)`

| | Android | iOS |
|---|---|---|
| 1 | Google's full-screen scanner opens with live edge detection. It captures automatically or with the shutter button. | The camera opens with live edge detection. The first time, iOS asks for camera permission. |
| 2 | The user can adjust the corners, rotate, and apply a filter. | The user adjusts the four corners. |
| 3 | The user confirms the scan. | A review screen offers rotation and a black and white "enhance" toggle. The user taps **Done**. |
| Result | `true`, with the image at `saveTo` | `true`, with the image at `saveTo` |

### `openFromGallery(saveTo)`

| | Android | iOS |
|---|---|---|
| 1 | The same scanner as `scanDocument` opens, with an extra button to import a photo from the gallery. | The system photo picker opens. |
| 2 | After import, the user can adjust the corners, rotate and apply a filter. | The edge editor opens on the chosen photo, with its edges already detected. |
| Result | `true`, with the image at `saveTo` | `true`, with the image at `saveTo` |

Google's ML Kit scanner has no gallery-only mode, which is why Android shows the camera with an import button rather than the gallery directly.

At any step, backing out (the back button, **Cancel**, or swiping the picker down on iOS) returns `false`.

## Handling the result

Both methods return a `Future<bool>`:

* `true`: the image is saved at `saveTo`.
* `false`: the user cancelled. Nothing was written.
* An exception: something went wrong. See [Errors](#errors).

About `saveTo`:

* It must be an absolute file path, such as one under `getApplicationDocumentsDirectory()` or `getTemporaryDirectory()`.
* Missing folders are created for you.
* An existing file at that path is replaced. Use a new path for each scan if you keep several, or if you show the image with `Image.file`: Flutter caches images by path, so reusing one can show the old scan.
* The image is always a JPEG, whatever extension you give the path. Use `.jpg`.
* Only one page is saved per call.

## Errors

Failures throw a `PlatformException`. Its `code` is one of:

| `code` | Meaning | What to do | Platforms |
|---|---|---|---|
| `invalid_argument` | `saveTo` is empty | Pass an absolute file path | Both |
| `save_failed` | The image could not be written to `saveTo` | Check the folder is writable, e.g. inside the app's documents or temporary folder | Both |
| `scan_failed` | Any other scanner error; `message` has the details | Show a generic error and let the user try again | Both |
| `camera_unavailable` | The device has no camera, e.g. an iOS simulator | Offer `openFromGallery` instead | iOS |
| `camera_permission_denied` | The user denied camera access | Explain why you need it and send them to the Settings app; iOS asks only once | iOS |
| `already_active` | A scan is already open | Ignore the extra tap, or disable the button while scanning | iOS |
| `no_view_controller` | No screen was found to show the scanner on | Call it only while your app is in the foreground with a screen showing | iOS |

```dart
try {
  final saved = await documentDetection.scanDocument(saveTo);
  // ...
} on PlatformException catch (e) {
  final message = switch (e.code) {
    'camera_permission_denied' =>
      'Allow camera access in Settings to scan documents.',
    'camera_unavailable' => 'No camera here. Try picking a photo instead.',
    'already_active' => null, // a scan is already open: nothing to show
    _ => 'Could not scan the document. Please try again.',
  };
  if (message != null) showError(message);
}
```

To open your app's page in the Settings app, use a package such as [`app_settings`](https://pub.dev/packages/app_settings) or [`permission_handler`](https://pub.dev/packages/permission_handler)'s `openAppSettings()`.

## Recipes

### Show the scan

```dart
if (await documentDetection.scanDocument(saveTo)) {
  setState(() => scannedFile = File(saveTo));
}

// In build():
if (scannedFile != null) Image.file(scannedFile!),
```

### Keep a scan only until it is uploaded or shared

Save it under the temporary folder, use it, then delete it:

```dart
final tmp = await getTemporaryDirectory();
final saveTo = '${tmp.path}/scan_${DateTime.now().millisecondsSinceEpoch}.jpg';

if (await documentDetection.scanDocument(saveTo)) {
  final file = File(saveTo);
  try {
    await upload(file); // or Share.shareXFiles([XFile(saveTo)]) with share_plus
  } finally {
    await file.delete();
  }
}
```

### Scan several pages

Each call saves one page, so call it once per page and number the files:

```dart
final pages = <String>[];
while (true) {
  final saveTo = '${dir.path}/doc_$docId/page_${pages.length + 1}.jpg';
  if (!await documentDetection.scanDocument(saveTo)) break; // cancelled: done
  pages.add(saveTo);
  if (!await askScanAnotherPage()) break;
}
```

### Let the user choose camera or gallery

```dart
final source = await showModalBottomSheet<bool>(
  context: context,
  builder: (context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ListTile(
        leading: const Icon(Icons.document_scanner),
        title: const Text('Scan with camera'),
        onTap: () => Navigator.pop(context, true),
      ),
      ListTile(
        leading: const Icon(Icons.photo_library),
        title: const Text('Choose from photos'),
        onTap: () => Navigator.pop(context, false),
      ),
    ],
  ),
);
if (source == null) return;
final saved = source
    ? await documentDetection.scanDocument(saveTo)
    : await documentDetection.openFromGallery(saveTo);
```

## Testing your app

The scanner is native UI, so it cannot run in widget tests. Replace it with a fake by setting `DocumentDetectionPlatform.instance`:

```dart
import 'package:document_detection/document_detection_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class FakeDocumentDetection extends DocumentDetectionPlatform
    with MockPlatformInterfaceMixin {
  /// What the next call returns: true for a scan, false for a cancel.
  bool result = true;

  /// Paths the app asked to save to.
  final calls = <String>[];

  @override
  Future<bool> scanDocument(String saveTo) async {
    calls.add(saveTo);
    return result;
  }

  @override
  Future<bool> openFromGallery(String saveTo) => scanDocument(saveTo);
}

void main() {
  late FakeDocumentDetection fake;

  setUp(() {
    fake = FakeDocumentDetection();
    DocumentDetectionPlatform.instance = fake;
  });

  testWidgets('a cancelled scan shows nothing', (tester) async {
    fake.result = false;
    // Pump your widget, tap its scan button, and check what it shows.
  });
}
```

The fake writes no file. If your widget reads the image after a scan, write a small test image to the path in the fake, inside `tester.runAsync`, or keep file access behind something you can fake too.

To throw an error instead, `throw PlatformException(code: 'camera_permission_denied')` from the fake.

Add `plugin_platform_interface` to your `dev_dependencies` for `MockPlatformInterfaceMixin`.

## Troubleshooting

**The iOS app closes as soon as the camera opens.**
`NSCameraUsageDescription` is missing from `ios/Runner/Info.plist`. See [Installation](#ios).

**`camera_permission_denied` every time on iOS.**
The user said no once, and iOS does not ask again. They must allow it in Settings > Privacy & Security > Camera, or in your app's page in Settings.

**`camera_unavailable` on iOS.**
The simulator has no camera. Use a real device, or test with `openFromGallery`.

**The Android scanner takes a while the first time, or fails offline.**
Google Play services downloads the scanner the first time an app uses it. Make sure the device is online and Play services is up to date. Devices without Google Play services (for example some Huawei phones and emulator images without Google APIs) cannot use the Android scanner.

**`pod install` fails with a deployment target error.**
Set `platform :ios, '15.5'` in `ios/Podfile` and the Runner target's iOS deployment target to 15.5 or later, or move the app to Swift Package Manager (15.0).

**The shown image doesn't change after a new scan.**
You saved to the same path, and Flutter's image cache still has the old one. Use a new path per scan, or call `FileImage(file).evict()` first.

## Limitations

* One page per call. See [Scan several pages](#scan-several-pages).
* JPEG only. No PDF output.
* No options yet for scanner mode, filters, or image quality.
* Android and iOS only.

Issues and pull requests are welcome on [GitHub](https://github.com/lakshmanaprabhu/document_detection/issues).

## Credits and licence

This plugin is MIT licensed. Its iOS scanner is [WeScan](https://github.com/WeTransfer/WeScan) 3.0.0 by WeTransfer, also MIT licensed, included unmodified except for how it finds its images and translations. See [WeScan-LICENSE](https://github.com/lakshmanaprabhu/document_detection/blob/main/ios/document_detection/WeScan-LICENSE).
