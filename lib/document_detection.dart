/// Scan documents from the camera or the photo library, with automatic
/// edge detection, and save a cropped, perspective-corrected JPEG.
library;

import 'document_detection_platform_interface.dart';

export 'src/document_detection_android.dart' show DocumentDetectionAndroid;

/// Entry point of the plugin.
///
/// ```dart
/// final saved = await DocumentDetection().scanDocument('/path/to/scan.jpg');
/// ```
///
/// Both methods return `true` once the image is saved to `saveTo`, and
/// `false` if the user cancelled. Failures throw a `PlatformException`
/// whose `code` is one of:
///
/// * `invalid_argument`: `saveTo` is empty.
/// * `already_active`: another scan is still in progress (iOS).
/// * `camera_unavailable`: the device has no camera, e.g. a simulator (iOS).
/// * `camera_permission_denied`: the user denied camera access (iOS).
/// * `no_view_controller`: no screen to show the scanner on (iOS).
/// * `save_failed`: the image could not be written to `saveTo`.
/// * `scan_failed`: any other scanner error.
class DocumentDetection {
  /// Opens the camera scanner, which finds the document's edges live, and
  /// saves the result as a JPEG at [saveTo] (an absolute file path).
  ///
  /// Missing parent directories are created, and an existing file at
  /// [saveTo] is replaced.
  Future<bool> scanDocument(String saveTo) {
    return DocumentDetectionPlatform.instance.scanDocument(saveTo);
  }

  /// Lets the user pick a photo, then adjust the detected edges, and saves
  /// the result as a JPEG at [saveTo] (an absolute file path).
  ///
  /// On iOS this opens the photo library straight away. On Android it opens
  /// the same scanner as [scanDocument], with an extra button to import from
  /// the gallery: Google's ML Kit scanner offers no gallery-only mode.
  Future<bool> openFromGallery(String saveTo) {
    return DocumentDetectionPlatform.instance.openFromGallery(saveTo);
  }
}
