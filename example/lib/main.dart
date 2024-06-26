import 'dart:async';
import 'dart:io';

import 'package:document_detection/document_detection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _platformVersion = 'Unknown';
  final _documentDetectionPlugin = DocumentDetection();
  String imagePath = '';

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> initPlatformState() async {
    String platformVersion;
    // Platform messages may fail, so we use a try/catch PlatformException.
    // We also handle the message potentially returning null.
    try {
      platformVersion = await _documentDetectionPlugin.getPlatformVersion() ??
          'Unknown platform version';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }

    // If the widget was removed from the tree while the asynchronous platform
    // message was in flight, we want to discard the reply rather than calling
    // setState to update our non-existent appearance.
    if (!mounted) return;

    setState(() {
      _platformVersion = platformVersion;
    });
  }

  static Future<String> findLocalPath() async {
    final directory = Platform.isAndroid
        ? await getExternalStorageDirectory()
        : await getApplicationDocumentsDirectory();
    String localPath = "${directory!.path}${Platform.pathSeparator}download";
    return createDirectoryIfNotExists(localPath);
  }

  static Future<String> createDirectoryIfNotExists(String localPath) async {
    Directory appDocDirFolder = Directory(localPath);
    if (await appDocDirFolder.exists()) {
      localPath = appDocDirFolder.path;
    } else {
      final Directory appDocDirNewFolder =
          await appDocDirFolder.create(recursive: true);
      localPath = appDocDirNewFolder.path;
    }
    return localPath;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Plugin example app'),
        ),
        body: SingleChildScrollView(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Running on: $_platformVersion\n'),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    imagePath = join(await findLocalPath(),
                        "${(DateTime.now().millisecondsSinceEpoch / 1000).round()}.jpeg");
                    bool? result =
                        await _documentDetectionPlugin.scanDocument(imagePath);
                    debugPrint('Result: ${result.toString()}');
                    if (result == true) {
                      setState(() {});
                    }
                  },
                  child: const Text('Scan Document'),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () async {
                    imagePath = join(await findLocalPath(),
                        "${(DateTime.now().millisecondsSinceEpoch / 1000).round()}.jpeg");
                    bool? result = await _documentDetectionPlugin
                        .openFromGallery(imagePath);
                    debugPrint('Result: ${result.toString()}');
                    if (result == true) {
                      setState(() {});
                    }
                  },
                  child: const Text('Open From Gallery'),
                ),
                const SizedBox(height: 20),
                if (imagePath.isNotEmpty)
                  Image(image: FileImage(File(imagePath.toString()))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
