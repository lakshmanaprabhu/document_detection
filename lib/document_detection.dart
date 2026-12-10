/// Scan documents from the camera or the photo library, with automatic
/// edge detection, and save a cropped, perspective-corrected JPEG.
///
/// Start with [DocumentDetection], which has the plugin's two methods:
///
/// * [DocumentDetection.scanDocument] scans from the camera.
/// * [DocumentDetection.openFromGallery] picks a photo, then lets the user
///   adjust its edges.
///
/// ## Setup
///
/// * **iOS**: add `NSCameraUsageDescription` to `ios/Runner/Info.plist`, and
///   use a deployment target of 15.0 or later (15.5 with CocoaPods).
/// * **Android**: nothing to set up. The device needs Google Play services,
///   which runs the scanner, so no camera permission is needed.
///
/// ## Example
///
/// ```dart
/// final dir = await getApplicationDocumentsDirectory(); // path_provider
/// final saveTo = '${dir.path}/scans/${DateTime.now().millisecondsSinceEpoch}.jpg';
///
/// try {
///   if (await DocumentDetection().scanDocument(saveTo)) {
///     // The JPEG is at saveTo.
///   } else {
///     // The user cancelled.
///   }
/// } on PlatformException catch (e) {
///   // e.code is one of the codes listed on DocumentDetection.
/// }
/// ```
///
/// To replace the scanner in your own tests, see
/// `DocumentDetectionPlatform.instance` in
/// `package:document_detection/document_detection_platform_interface.dart`.
library;

import 'document_detection_platform_interface.dart';

export 'src/document_detection_android.dart' show DocumentDetectionAndroid;

/// Scans a document and saves it as a JPEG.
///
/// Create one with `DocumentDetection()` and call [scanDocument] or
/// [openFromGallery]. The object holds no state, so a single instance can be
/// shared, or a new one made for each call.
///
/// ```dart
/// final saved = await DocumentDetection().scanDocument('/path/to/scan.jpg');
/// ```
///
/// ## Results
///
/// Both methods return:
///
/// * `true` once the image is saved to `saveTo`;
/// * `false` if the user cancelled, in which case nothing is written.
///
/// ## Errors
///
/// Failures throw a `PlatformException` (from `package:flutter/services.dart`)
/// whose `code` is one of:
///
/// | code | Meaning | Platforms |
/// |---|---|---|
/// | `invalid_argument` | `saveTo` is empty. | Both |
/// | `save_failed` | The image could not be written to `saveTo`. | Both |
/// | `scan_failed` | Any other scanner error; `message` has the details. | Both |
/// | `camera_unavailable` | The device has no camera, e.g. a simulator. | iOS |
/// | `camera_permission_denied` | The user denied camera access. iOS asks only once; after that the user must allow it in Settings. | iOS |
/// | `already_active` | Another scan is still open. | iOS |
/// | `no_view_controller` | No screen to show the scanner on, e.g. the app is in the background. | iOS |
///
/// ```dart
/// try {
///   await DocumentDetection().scanDocument(saveTo);
/// } on PlatformException catch (e) {
///   if (e.code == 'camera_permission_denied') {
///     // Explain why the camera is needed, and point to Settings.
///   }
/// }
/// ```
///
/// ## The `saveTo` path
///
/// * Must be an absolute file path, e.g. under the app's documents or
///   temporary folder.
/// * Missing parent folders are created.
/// * An existing file there is replaced. Use a new path per scan if you show
///   it with `Image.file`, since Flutter caches images by path.
/// * The image is always a JPEG, whatever the extension.
/// * One page is saved per call.
class DocumentDetection {
  /// Opens the camera scanner and saves the scanned page as a JPEG at
  /// [saveTo] (an absolute file path).
  ///
  /// What the user sees:
  ///
  /// * **Android**: Google's ML Kit document scanner, with live edge
  ///   detection, automatic capture, and corner, rotate and filter editing.
  ///   It runs in Google Play services, so the app needs no camera permission.
  /// * **iOS**: a camera view with live edge detection, then a corner editor
  ///   and a review screen with rotation and a black and white "enhance"
  ///   toggle. The first call asks for camera permission.
  ///
  /// Returns `true` once the image is saved, or `false` if the user
  /// cancelled. Throws a `PlatformException` on failure; see the error codes
  /// on [DocumentDetection].
  ///
  /// ```dart
  /// final saved = await DocumentDetection().scanDocument(saveTo);
  /// if (saved) setState(() => scan = File(saveTo));
  /// ```
  Future<bool> scanDocument(String saveTo) {
    return DocumentDetectionPlatform.instance.scanDocument(saveTo);
  }

  /// Lets the user pick a photo, adjust its detected edges, and saves the
  /// result as a JPEG at [saveTo] (an absolute file path).
  ///
  /// What the user sees:
  ///
  /// * **iOS**: the system photo picker, then the corner editor and review
  ///   screen on the chosen photo. No photo library permission is needed.
  /// * **Android**: the same scanner as [scanDocument], with an extra button
  ///   to import a photo from the gallery. Google's ML Kit scanner offers no
  ///   gallery-only mode.
  ///
  /// Returns `true` once the image is saved, or `false` if the user
  /// cancelled. Throws a `PlatformException` on failure; see the error codes
  /// on [DocumentDetection].
  ///
  /// ```dart
  /// final saved = await DocumentDetection().openFromGallery(saveTo);
  /// ```
  Future<bool> openFromGallery(String saveTo) {
    return DocumentDetectionPlatform.instance.openFromGallery(saveTo);
  }
}
