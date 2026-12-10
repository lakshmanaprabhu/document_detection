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
  bool _busy = false;
  String _status = 'No document scanned yet.';

  /// A new file in the app's documents folder for each scan.
  Future<String> _newScanPath() async {
    final dir = await getApplicationDocumentsDirectory();
    return '${dir.path}/scans/${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  /// Runs [scan] (scanDocument or openFromGallery) and shows the outcome.
  Future<void> _run(Future<bool> Function(String saveTo) scan) async {
    // Disable the buttons while the scanner is open: a second tap would
    // fail with already_active on iOS.
    setState(() => _busy = true);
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
      status = switch (e.code) {
        'camera_permission_denied' =>
          'Camera access is off. Allow it in Settings to scan.',
        'camera_unavailable' => 'No camera here. Try "Open from gallery".',
        _ => 'Failed (${e.code}): ${e.message}',
      };
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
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
            onPressed: _busy
                ? null
                : () => _run(_documentDetection.scanDocument),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.photo_library),
            label: const Text('Open from gallery'),
            onPressed: _busy
                ? null
                : () => _run(_documentDetection.openFromGallery),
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
