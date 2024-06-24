import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'document_detection_method_channel.dart';

abstract class DocumentDetectionPlatform extends PlatformInterface {
  /// Constructs a DocumentDetectionPlatform.
  DocumentDetectionPlatform() : super(token: _token);

  static final Object _token = Object();

  static DocumentDetectionPlatform _instance = MethodChannelDocumentDetection();

  /// The default instance of [DocumentDetectionPlatform] to use.
  ///
  /// Defaults to [MethodChannelDocumentDetection].
  static DocumentDetectionPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [DocumentDetectionPlatform] when
  /// they register themselves.
  static set instance(DocumentDetectionPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }

  Future<bool> scanDocument(String saveTo, bool canUseGallery) {
    throw UnimplementedError('scanDocument() has not been implemented.');
  }

  Future<bool> openFromGallery(String saveTo) {
    throw UnimplementedError('openFromGallery() has not been implemented.');
  }
}
