import 'document_detection_platform_interface.dart';

class DocumentDetection {
  Future<String?> getPlatformVersion() {
    return DocumentDetectionPlatform.instance.getPlatformVersion();
  }

  Future<bool> scanDocument(String saveTo) async {
    return DocumentDetectionPlatform.instance.scanDocument(saveTo);
  }

  Future<bool> openFromGallery(String saveTo) {
    return DocumentDetectionPlatform.instance.openFromGallery(saveTo);
  }
}
