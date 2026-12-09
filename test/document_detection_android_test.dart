import 'dart:io';

import 'package:document_detection/document_detection.dart';
import 'package:document_detection/document_detection_platform_interface.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_document_scanner/google_mlkit_document_scanner.dart';

/// Stands in for ML Kit's scanner: returns [images], or throws [error].
class FakeScanner implements DocumentScanner {
  FakeScanner(this.options, {this.images, this.error});

  @override
  final DocumentScannerOptions options;
  final List<String>? images;
  final PlatformException? error;
  bool closed = false;

  @override
  String get id => 'fake';

  @override
  Future<DocumentScanningResult> scanDocument() async {
    final e = error;
    if (e != null) throw e;
    return DocumentScanningResult(pdf: null, images: images);
  }

  @override
  Future<void> close() async => closed = true;
}

void main() {
  late Directory tmp;
  late File source;
  FakeScanner? last;

  DocumentDetectionAndroid android({
    List<String>? images,
    PlatformException? error,
  }) => DocumentDetectionAndroid(
    scannerFactory: (options) =>
        last = FakeScanner(options, images: images, error: error),
  );

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('document_detection_test');
    source = File('${tmp.path}/mlkit_output.jpg');
    await source.writeAsBytes([1, 2, 3]);
    last = null;
  });

  tearDown(() => tmp.delete(recursive: true));

  test('registerWith makes it the platform instance', () {
    DocumentDetectionAndroid.registerWith();
    expect(DocumentDetectionPlatform.instance, isA<DocumentDetectionAndroid>());
  });

  test('copies the scan to saveTo, creating missing folders', () async {
    final saveTo = '${tmp.path}/nested/dir/scan.jpg';
    expect(await android(images: [source.path]).scanDocument(saveTo), isTrue);
    expect(await File(saveTo).readAsBytes(), [1, 2, 3]);
    expect(last!.closed, isTrue);
  });

  test('replaces an existing file at saveTo', () async {
    final saveTo = '${tmp.path}/scan.jpg';
    await File(saveTo).writeAsBytes([9, 9]);
    await android(images: [source.path]).scanDocument(saveTo);
    expect(await File(saveTo).readAsBytes(), [1, 2, 3]);
  });

  test(
    'asks ML Kit for one JPEG page, gallery import only when asked',
    () async {
      final saveTo = '${tmp.path}/scan.jpg';
      await android(images: [source.path]).scanDocument(saveTo);
      expect(last!.options.isGalleryImport, isFalse);
      expect(last!.options.pageLimit, 1);
      expect(last!.options.documentFormats, {DocumentFormat.jpeg});

      await android(images: [source.path]).openFromGallery(saveTo);
      expect(last!.options.isGalleryImport, isTrue);
    },
  );

  test('a cancelled scan returns false and still closes the scanner', () async {
    final scanner = android(
      error: PlatformException(
        code: 'DocumentScanner',
        message: 'Operation cancelled',
      ),
    );
    expect(await scanner.scanDocument('${tmp.path}/scan.jpg'), isFalse);
    expect(last!.closed, isTrue);
    expect(File('${tmp.path}/scan.jpg').existsSync(), isFalse);
  });

  test('no images returns false', () async {
    expect(
      await android(images: const []).scanDocument('${tmp.path}/scan.jpg'),
      isFalse,
    );
  });

  test('other ML Kit errors become scan_failed', () async {
    final scanner = android(
      error: PlatformException(
        code: 'DocumentScanner',
        message: 'Failed to start document scanner',
      ),
    );
    await expectLater(
      scanner.scanDocument('${tmp.path}/scan.jpg'),
      throwsA(
        isA<PlatformException>()
            .having((e) => e.code, 'code', 'scan_failed')
            .having(
              (e) => e.message,
              'message',
              'Failed to start document scanner',
            ),
      ),
    );
    expect(last!.closed, isTrue);
  });

  test('a write failure becomes save_failed', () async {
    // A regular file where a folder is needed makes the copy fail.
    final blocker = File('${tmp.path}/blocker');
    await blocker.writeAsString('x');
    await expectLater(
      android(images: [source.path]).scanDocument('${blocker.path}/scan.jpg'),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'save_failed'),
      ),
    );
  });

  test('an empty path is rejected before the scanner opens', () async {
    await expectLater(
      android(images: [source.path]).scanDocument(''),
      throwsA(
        isA<PlatformException>().having(
          (e) => e.code,
          'code',
          'invalid_argument',
        ),
      ),
    );
    expect(last, isNull);
  });
}
