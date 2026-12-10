# document_detection_example

A one-screen app that shows how to use the
[document_detection](https://pub.dev/packages/document_detection) plugin: scan a
document from the camera or the photo library, then show the saved image.

The code, with comments, is in [lib/main.dart](lib/main.dart). A walkthrough is in
[example.md](example.md).

## Run it

```sh
flutter run
```

Use a real device for the camera: the iOS simulator has none, and the Android
emulator needs a Google Play system image. To run it on an iPhone, open
`ios/Runner.xcworkspace` in Xcode and pick your signing team under
**Signing & Capabilities** first.

The integration test in `integration_test/` checks the plugin is registered and
its native side answers:

```sh
flutter test integration_test
```
