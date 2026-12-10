## 0.1.0

First release on pub.dev.

* `scanDocument(saveTo)`: scan from the camera with automatic edge detection.
* `openFromGallery(saveTo)`: pick a photo, then adjust its detected edges.
* Android: Google ML Kit document scanner (no camera permission needed).
* iOS: WeScan 3.0.0, built into the plugin, so apps need no Podfile changes.
  Works with both Swift Package Manager and CocoaPods.
* Both methods return `false` on cancel and throw a `PlatformException` with a
  documented `code` on failure (see the README).
