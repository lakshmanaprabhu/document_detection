import 'dart:io';

import 'package:document_detection/document_detection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

void main() => runApp(const MaterialApp(home: ScanPage()));

/// Scans a document from the camera or the gallery and shows the result.
class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _documentDetection = DocumentDetection();
  File? _scan;
  String _status = 'No document scanned yet.';

  /// A new file in the app's documents folder for each scan.
  Future<String> _newScanPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/scans/${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  Future<void> _run(Future<bool> Function(String saveTo) scan) async {
    final saveTo = await _newScanPath();
    String status;
    File? file;
    try {
      if (await scan(saveTo)) {
        file = File(saveTo);
        status = 'Saved to $saveTo';
      } else {
        status = 'Cancelled.';
      }
    } on PlatformException catch (e) {
      status = 'Failed (${e.code}): ${e.message}';
    }
    if (!mounted) return;
    setState(() {
      _status = status;
      if (file != null) _scan = file;
    });
  }

  @override
  Widget build(BuildContext context) {
    final scan = _scan;
    return Scaffold(
      appBar: AppBar(title: const Text('document_detection example')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilledButton.icon(
            icon: const Icon(Icons.document_scanner),
            label: const Text('Scan document'),
            onPressed: () => _run(_documentDetection.scanDocument),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.photo_library),
            label: const Text('Open from gallery'),
            onPressed: () => _run(_documentDetection.openFromGallery),
          ),
          const SizedBox(height: 16),
          Text(_status, key: const Key('status')),
          if (scan != null) ...[
            const SizedBox(height: 16),
            // A new path per scan, so the image cache never shows a stale one.
            Image.file(scan),
          ],
        ],
      ),
    );
  }
}
