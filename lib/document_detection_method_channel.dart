import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';
import 'package:path/path.dart';

import 'document_detection_platform_interface.dart';

/// An implementation of [DocumentDetectionPlatform] that uses method channels.
class MethodChannelDocumentDetection extends DocumentDetectionPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('document_detection');

  @override
  Future<String?> getPlatformVersion() async {
    final version =
        await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<bool> scanDocument(String saveTo) async {
    if (Platform.isAndroid) {
      DocumentScanner documentScanner = DocumentScanner(
        options: DocumentScannerOptions(
          documentFormat: DocumentFormat.jpeg,
          mode: ScannerMode.filter,
          isGalleryImport: false,
          pageLimit: 1,
        ),
      );
      DocumentScanningResult result = await documentScanner.scanDocument();
      documentScanner.close();

      if (result.images.isEmpty) {
        return false;
      }

      await copyFile(result, saveTo);

      return true;
    }

    return await methodChannel.invokeMethod('scan_document', {
      'save_to': saveTo,
      'can_use_gallery': false,
    });
  }

  @override
  Future<bool> openFromGallery(String saveTo) async {
    if (Platform.isAndroid) {
      DocumentScanner documentScanner = DocumentScanner(
        options: DocumentScannerOptions(
          documentFormat: DocumentFormat.jpeg,
          mode: ScannerMode.filter,
          isGalleryImport: true,
          pageLimit: 1,
        ),
      );
      DocumentScanningResult result = await documentScanner.scanDocument();
      documentScanner.close();

      if (result.images.isEmpty) {
        return false;
      }

      await copyFile(result, saveTo);

      return true;
    }
    return await methodChannel.invokeMethod('open_from_gallery', {
      'save_to': saveTo,
      'can_use_gallery': true,
    });
  }

  Future<void> copyFile(DocumentScanningResult result, String saveTo) async {
    final File image = File(result.images.first);

    final String directory = dirname(saveTo);
    if (!await Directory(directory).exists()) {
      await Directory(directory).create(recursive: true);
    }

    final File newImage = await image.copy(saveTo);
    debugPrint('File saved to: $newImage');
  }
}
