# document_detection

[![pub package](https://img.shields.io/pub/v/document_detection.svg)](https://pub.dev/packages/document_detection)
[![pub points](https://img.shields.io/pub/points/document_detection?logo=dart)](https://pub.dev/packages/document_detection/score)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A Flutter plugin that scans documents from the camera or the photo library, finds their edges automatically, and saves a cropped, perspective-corrected JPEG.

## Platform support

| Android | iOS |
| :-----: | :-: |
|    ✓    |  ✓  |

| | Android | iOS |
|---|---|---|
| Scanner | [Google ML Kit document scanner](https://developers.google.com/ml-kit/vision/doc-scanner) | [WeScan](https://github.com/WeTransfer/WeScan) 3.0.0, built into the plugin |
| Minimum | Android 5.0 (API 21), with Google Play services | iOS 15.0 (Swift Package Manager) or 15.5 (CocoaPods) |
| Camera permission | Not needed: the scanner runs in Google Play services | Needed: add `NSCameraUsageDescription` (see below) |

## Features

* Scan a document with the camera, with live edge detection
* Pick a photo from the library and adjust its detected edges
* Saves one cropped, perspective-corrected JPEG to the path you choose
* Works with Swift Package Manager and CocoaPods on iOS, with no Podfile changes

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

The photo library needs no permission: the system picker runs outside your app.

Your app's iOS deployment target must be at least 15.0, or 15.5 if it still uses CocoaPods. This comes from `google_mlkit_document_scanner`, which the plugin uses on Android.

### Android

Nothing to set up. Your app's `minSdk` must be at least 21, which Flutter's default (24) already meets. The device needs Google Play services.

## Usage

```dart
import 'package:document_detection/document_detection.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

final documentDetection = DocumentDetection();

Future<void> scan() async {
  final dir = await getApplicationDocumentsDirectory();
  final saveTo = '${dir.path}/scans/${DateTime.now().millisecondsSinceEpoch}.jpg';

  try {
    final saved = await documentDetection.scanDocument(saveTo);
    // or: await documentDetection.openFromGallery(saveTo);
    if (saved) {
      // The scan is at saveTo.
    } else {
      // The user cancelled.
    }
  } on PlatformException catch (e) {
    // See "Errors" below for e.code.
  }
}
```

`saveTo` must be an absolute file path. Missing folders are created, and an existing file is replaced. The image is always a JPEG.

### Gallery on Android

On iOS, `openFromGallery` opens the photo library straight away. Google's ML Kit scanner has no gallery-only mode, so on Android `openFromGallery` opens the same scanner as `scanDocument`, with an extra button to import a photo from the gallery.

## Errors

Both methods return `false` when the user cancels. Anything else that goes wrong throws a `PlatformException`:

| `code` | Meaning | Platforms |
|---|---|---|
| `invalid_argument` | `saveTo` is empty | Both |
| `save_failed` | The image could not be written to `saveTo` | Both |
| `scan_failed` | Any other scanner error | Both |
| `camera_unavailable` | The device has no camera, e.g. an iOS simulator | iOS |
| `camera_permission_denied` | The user denied camera access | iOS |
| `already_active` | Another scan is still in progress | iOS |
| `no_view_controller` | No screen was found to show the scanner on | iOS |

## Example

The [example app](example/lib/main.dart) scans from the camera or the gallery and shows the result.

## Credits and licence

This plugin is MIT licensed. Its iOS scanner is [WeScan](https://github.com/WeTransfer/WeScan) 3.0.0 by WeTransfer, also MIT licensed, included unmodified except for how it finds its images and translations; see [ios/document_detection/WeScan-LICENSE](ios/document_detection/WeScan-LICENSE).
