import Flutter
import UIKit

/// Flutter entry point for the iOS side of `document_detection`.
///
/// Handles two method calls on the `document_detection` channel:
/// - `scan_document`: opens the camera scanner with automatic edge detection.
/// - `open_from_gallery`: lets the user pick a photo, then adjust its edges.
///
/// Both take a `save_to` argument (an absolute file path) and answer `true`
/// once the cropped image is written there, `false` if the user cancelled,
/// or a `FlutterError` if something went wrong.
public class DocumentDetectionPlugin: NSObject, FlutterPlugin {
    /// The scan in progress, if any. Only one can run at a time.
    private var session: DocumentScanSession?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "document_detection", binaryMessenger: registrar.messenger())
        let instance = DocumentDetectionPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let source: DocumentScanSession.Source
        switch call.method {
        case "scan_document":
            source = .camera
        case "open_from_gallery":
            source = .gallery
        default:
            result(FlutterMethodNotImplemented)
            return
        }

        guard let args = call.arguments as? [String: Any],
              let saveTo = args["save_to"] as? String, !saveTo.isEmpty else {
            result(FlutterError(code: "invalid_argument", message: "save_to must be a non-empty file path.", details: nil))
            return
        }
        guard session == nil else {
            result(FlutterError(code: "already_active", message: "A document scan is already in progress.", details: nil))
            return
        }
        if source == .camera && !UIImagePickerController.isSourceTypeAvailable(.camera) {
            result(FlutterError(code: "camera_unavailable", message: "This device has no camera available.", details: nil))
            return
        }
        guard let presenter = Self.topViewController() else {
            result(FlutterError(code: "no_view_controller", message: "Could not find a view controller to present the scanner from.", details: nil))
            return
        }

        let session = DocumentScanSession(saveTo: saveTo, result: result) { [weak self] in
            self?.session = nil
        }
        self.session = session
        session.start(source, from: presenter)
    }

    /// The view controller currently on screen, found through the active
    /// window scene (Flutter's UIScene lifecycle), falling back to the app
    /// delegate's window for apps that still use the older lifecycle.
    private static func topViewController() -> UIViewController? {
        let windows = UIApplication.shared.connectedScenes
            .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
        let window = windows.first(where: { $0.isKeyWindow })
            ?? windows.first
            ?? UIApplication.shared.delegate?.window ?? nil

        var top = window?.rootViewController
        while let presented = top?.presentedViewController, !presented.isBeingDismissed {
            top = presented
        }
        return top
    }
}
