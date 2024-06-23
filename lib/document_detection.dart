import 'document_detection_platform_interface.dart';

class DocumentDetection {
  Future<String?> getPlatformVersion() {
    return DocumentDetectionPlatform.instance.getPlatformVersion();
  }

  Future<bool> scanDocument(
    String saveTo, {
    bool canUseGallery = true,
  }) async {
    return DocumentDetectionPlatform.instance.scanDocument(
      saveTo,
      canUseGallery,
    );
  }
}
