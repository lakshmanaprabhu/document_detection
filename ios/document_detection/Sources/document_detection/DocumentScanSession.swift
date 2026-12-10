import Flutter
import UIKit

/// One scan, from presenting the UI to answering Flutter exactly once.
///
/// Camera: WeScan's `ImageScannerController` finds the document edges live.
/// Gallery: the system photo picker, then WeScan's edge editor on that photo.
final class DocumentScanSession: NSObject {
    enum Source {
        case camera
        case gallery
    }

    private let saveTo: String
    private var result: FlutterResult?
    private let onFinish: () -> Void

    init(saveTo: String, result: @escaping FlutterResult, onFinish: @escaping () -> Void) {
        self.saveTo = saveTo
        self.result = result
        self.onFinish = onFinish
    }

    func start(_ source: Source, from presenter: UIViewController) {
        switch source {
        case .camera:
            presenter.present(makeScanner(image: nil), animated: true)
        case .gallery:
            let picker = UIImagePickerController()
            picker.sourceType = .photoLibrary
            picker.delegate = self
            // A swipe-down dismissal skips the cancel callback; catch it here.
            picker.presentationController?.delegate = self
            presenter.present(picker, animated: true)
        }
    }

    private func makeScanner(image: UIImage?) -> ImageScannerController {
        let scanner = ImageScannerController(image: image, delegate: self)
        scanner.modalPresentationStyle = .fullScreen
        scanner.isModalInPresentation = true
        scanner.overrideUserInterfaceStyle = .dark
        scanner.view.backgroundColor = .black

        // Keep WeScan's bar opaque on iOS 15+ (WeTransfer/WeScan#320). Set on
        // this navigation bar only, never through UINavigationBar.appearance(),
        // so the host app's own styling is left alone.
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        scanner.navigationBar.standardAppearance = appearance
        scanner.navigationBar.scrollEdgeAppearance = appearance
        return scanner
    }

    /// Sends `value` to Flutter, once; later calls are ignored.
    private func finish(_ value: Any?) {
        guard let result = result else { return }
        self.result = nil
        result(value)
        onFinish()
    }

    private func save(_ image: UIImage) -> FlutterError? {
        guard let data = image.jpegData(compressionQuality: 0.95) else {
            return FlutterError(code: "save_failed", message: "Could not encode the scanned image as JPEG.", details: nil)
        }
        let url = URL(fileURLWithPath: saveTo)
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try data.write(to: url, options: .atomic)
            return nil
        } catch {
            return FlutterError(code: "save_failed", message: "Could not write the scanned image to \(saveTo).", details: error.localizedDescription)
        }
    }
}

extension DocumentScanSession: ImageScannerControllerDelegate {
    func imageScannerController(_ scanner: ImageScannerController, didFinishScanningWithResults results: ImageScannerResults) {
        let scan = results.doesUserPreferEnhancedScan ? (results.enhancedScan ?? results.croppedScan) : results.croppedScan
        let error = save(scan.image)
        scanner.dismiss(animated: true) {
            self.finish(error ?? true)
        }
    }

    func imageScannerControllerDidCancel(_ scanner: ImageScannerController) {
        scanner.dismiss(animated: true) {
            self.finish(false)
        }
    }

    func imageScannerController(_ scanner: ImageScannerController, didFailWithError error: Error) {
        let code = (error as? ImageScannerControllerError) == .authorization ? "camera_permission_denied" : "scan_failed"
        scanner.dismiss(animated: true) {
            self.finish(FlutterError(code: code, message: error.localizedDescription, details: nil))
        }
    }
}

extension DocumentScanSession: UIAdaptivePresentationControllerDelegate {
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) {
        finish(false)
    }
}

extension DocumentScanSession: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true) {
            self.finish(false)
        }
    }

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
        guard let image = info[.originalImage] as? UIImage else {
            picker.dismiss(animated: true) {
                self.finish(FlutterError(code: "scan_failed", message: "The selected item is not an image.", details: nil))
            }
            return
        }
        // Present the edge editor from whatever presented the picker.
        let presenter = picker.presentingViewController
        picker.dismiss(animated: true) {
            guard let presenter = presenter else {
                self.finish(FlutterError(code: "no_view_controller", message: "Could not present the edge editor.", details: nil))
                return
            }
            presenter.present(self.makeScanner(image: image), animated: true)
        }
    }
}
