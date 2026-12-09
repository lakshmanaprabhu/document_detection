import 'package:document_detection/document_detection.dart';
import 'package:document_detection/document_detection_method_channel.dart';
import 'package:document_detection/document_detection_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class FakePlatform
    with MockPlatformInterfaceMixin
    implements DocumentDetectionPlatform {
  final calls = <String>[];

  @override
  Future<bool> scanDocument(String saveTo) async {
    calls.add('scan:$saveTo');
    return true;
  }

  @override
  Future<bool> openFromGallery(String saveTo) async {
    calls.add('gallery:$saveTo');
    return false;
  }
}

void main() {
  test('the method channel is the default implementation', () {
    expect(
      DocumentDetectionPlatform.instance,
      isA<MethodChannelDocumentDetection>(),
    );
  });

  test('DocumentDetection forwards to the platform implementation', () async {
    final fake = FakePlatform();
    DocumentDetectionPlatform.instance = fake;

    expect(await DocumentDetection().scanDocument('/a.jpg'), isTrue);
    expect(await DocumentDetection().openFromGallery('/b.jpg'), isFalse);
    expect(fake.calls, ['scan:/a.jpg', 'gallery:/b.jpg']);
  });
}
