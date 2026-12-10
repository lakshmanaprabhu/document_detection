import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'document_detection_method_channel.dart';

/// The interface each platform implementation of `document_detection`
/// extends.
///
/// Apps use `DocumentDetection` instead. This class is useful in tests,
/// where the native scanner cannot run: extend it with a fake and set
/// [instance].
///
/// ```dart
/// class FakeDocumentDetection extends DocumentDetectionPlatform
///     with MockPlatformInterfaceMixin {
///   @override
///   Future<bool> scanDocument(String saveTo) async => true;
///
///   @override
///   Future<bool> openFromGallery(String saveTo) async => false; // cancelled
/// }
///
/// setUp(() => DocumentDetectionPlatform.instance = FakeDocumentDetection());
/// ```
///
/// `MockPlatformInterfaceMixin` comes from `package:plugin_platform_interface`.
abstract class DocumentDetectionPlatform extends PlatformInterface {
  /// Constructs a DocumentDetectionPlatform.
  DocumentDetectionPlatform() : super(token: _token);

  static final Object _token = Object();

  static DocumentDetectionPlatform _instance = MethodChannelDocumentDetection();

  /// The default instance of [DocumentDetectionPlatform] to use.
  ///
  /// Defaults to [MethodChannelDocumentDetection], the iOS implementation.
  /// On Android, [DocumentDetectionPlatform.instance] is replaced at startup
  /// by `DocumentDetectionAndroid`.
  static DocumentDetectionPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [DocumentDetectionPlatform] when
  /// they register themselves.
  static set instance(DocumentDetectionPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  /// See `DocumentDetection.scanDocument`.
  Future<bool> scanDocument(String saveTo) {
    throw UnimplementedError('scanDocument() has not been implemented.');
  }

  /// See `DocumentDetection.openFromGallery`.
  Future<bool> openFromGallery(String saveTo) {
    throw UnimplementedError('openFromGallery() has not been implemented.');
  }
}
