import 'package:document_detection/document_detection.dart';
import 'package:document_detection/document_detection_method_channel.dart';
import 'package:document_detection/document_detection_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockDocumentDetectionPlatform
    with MockPlatformInterfaceMixin
    implements DocumentDetectionPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<bool> scanDocument(String saveTo) {
    throw UnimplementedError();
  }

  @override
  Future<bool> openFromGallery(String saveTo) {
    throw UnimplementedError();
  }
}

void main() {
  final DocumentDetectionPlatform initialPlatform =
      DocumentDetectionPlatform.instance;

  test('$MethodChannelDocumentDetection is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelDocumentDetection>());
  });

  test('getPlatformVersion', () async {
    DocumentDetection documentDetectionPlugin = DocumentDetection();
    MockDocumentDetectionPlatform fakePlatform =
        MockDocumentDetectionPlatform();
    DocumentDetectionPlatform.instance = fakePlatform;

    expect(await documentDetectionPlugin.getPlatformVersion(), '42');
  });
}
