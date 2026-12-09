import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'document_detection_platform_interface.dart';

/// The iOS implementation of [DocumentDetectionPlatform], which talks to the
/// native scanner (built on WeScan) over a method channel.
class MethodChannelDocumentDetection extends DocumentDetectionPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('document_detection');

  @override
  Future<bool> scanDocument(String saveTo) => _invoke('scan_document', saveTo);

  @override
  Future<bool> openFromGallery(String saveTo) =>
      _invoke('open_from_gallery', saveTo);

  Future<bool> _invoke(String method, String saveTo) async {
    if (saveTo.isEmpty) {
      throw PlatformException(
        code: 'invalid_argument',
        message: 'saveTo must be a non-empty file path.',
      );
    }
    final saved = await methodChannel.invokeMethod<bool>(method, {
      'save_to': saveTo,
    });
    return saved ?? false;
  }
}
