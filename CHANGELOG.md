## 0.1.1

Documentation only; no change to the plugin's behaviour.

* README: what the user sees on each platform, how to handle each error code,
  recipes (show, share or upload, several pages, camera or gallery), testing
  your app with a fake, troubleshooting and limitations.
* Example: a walkthrough on the pub.dev Example tab, and the example app now
  disables its buttons during a scan and explains permission errors.
* API docs: setup, results, error codes, the `saveTo` rules and examples on
  `DocumentDetection`, and how to fake the platform in tests.

## 0.1.0

First release on pub.dev.

* `scanDocument(saveTo)`: scan from the camera with automatic edge detection.
* `openFromGallery(saveTo)`: pick a photo, then adjust its detected edges.
* Android: Google ML Kit document scanner (no camera permission needed).
* iOS: WeScan 3.0.0, built into the plugin, so apps need no Podfile changes.
  Works with both Swift Package Manager and CocoaPods.
* Both methods return `false` on cancel and throw a `PlatformException` with a
  documented `code` on failure (see the README).
