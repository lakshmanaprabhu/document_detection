import 'package:document_detection/document_detection_method_channel.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final platform = MethodChannelDocumentDetection();
  const channel = MethodChannel('document_detection');
  final calls = <MethodCall>[];
  Object? reply;

  setUp(() {
    calls.clear();
    reply = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          final r = reply;
          if (r is PlatformException) throw r;
          return r;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('scanDocument sends scan_document with save_to', () async {
    expect(await platform.scanDocument('/tmp/a.jpg'), isTrue);
    expect(calls.single.method, 'scan_document');
    expect(calls.single.arguments, {'save_to': '/tmp/a.jpg'});
  });

  test('openFromGallery sends open_from_gallery with save_to', () async {
    expect(await platform.openFromGallery('/tmp/b.jpg'), isTrue);
    expect(calls.single.method, 'open_from_gallery');
    expect(calls.single.arguments, {'save_to': '/tmp/b.jpg'});
  });

  test('a cancelled scan returns false', () async {
    reply = false;
    expect(await platform.scanDocument('/tmp/a.jpg'), isFalse);
  });

  test('a null reply is treated as not saved', () async {
    reply = null;
    expect(await platform.scanDocument('/tmp/a.jpg'), isFalse);
  });

  test('native errors reach the caller unchanged', () async {
    reply = PlatformException(code: 'camera_permission_denied');
    await expectLater(
      platform.scanDocument('/tmp/a.jpg'),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          'camera_permission_denied',
        ),
      ),
    );
  });

  test('an empty path is rejected without calling native code', () async {
    await expectLater(
      platform.scanDocument(''),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          'invalid_argument',
        ),
      ),
    );
    expect(calls, isEmpty);
  });
}
