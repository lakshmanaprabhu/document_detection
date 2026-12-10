import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

import '../document_detection_platform_interface.dart';

/// The Android implementation of `document_detection`, built on Google's
/// ML Kit document scanner (which runs in Google Play services, so the app
/// needs no camera permission of its own).
///
/// Registered automatically at startup; apps never use it directly.
class DocumentDetectionAndroid extends DocumentDetectionPlatform {
  /// Creates the Android implementation.
  DocumentDetectionAndroid({
    @visibleForTesting
    DocumentScanner Function(DocumentScannerOptions)? scannerFactory,
  }) : _scannerFactory =
           scannerFactory ?? ((options) => DocumentScanner(options: options));

  final DocumentScanner Function(DocumentScannerOptions) _scannerFactory;

  /// Makes this the [DocumentDetectionPlatform] in use. Called by Flutter's
  /// plugin registrant.
  static void registerWith() {
    DocumentDetectionPlatform.instance = DocumentDetectionAndroid();
  }

  @override
  Future<bool> scanDocument(String saveTo) =>
      _scan(saveTo, galleryImport: false);

  @override
  Future<bool> openFromGallery(String saveTo) =>
      _scan(saveTo, galleryImport: true);

  Future<bool> _scan(String saveTo, {required bool galleryImport}) async {
    if (saveTo.isEmpty) {
      throw PlatformException(
        code: 'invalid_argument',
        message: 'saveTo must be a non-empty file path.',
      );
    }

    final scanner = _scannerFactory(
      DocumentScannerOptions(
        documentFormats: const {DocumentFormat.jpeg},
        mode: ScannerMode.filter,
        isGalleryImport: galleryImport,
        pageLimit: 1,
      ),
    );

    final List<String>? images;
    try {
      images = (await scanner.scanDocument()).images;
    } on PlatformException catch (e) {
      // ML Kit reports the user backing out as an error; it is not one here.
      if (e.message == 'Operation cancelled') return false;
      throw PlatformException(
        code: 'scan_failed',
        message: e.message,
        details: e.details,
      );
    } finally {
      await scanner.close();
    }

    if (images == null || images.isEmpty) return false;

    try {
      final target = File(saveTo);
      await target.parent.create(recursive: true);
      await File(images.first).copy(target.path);
    } on FileSystemException catch (e) {
      throw PlatformException(
        code: 'save_failed',
        message: 'Could not write the scanned image to $saveTo.',
        details: e.message,
      );
    }
    return true;
  }
}
