import Foundation

extension Bundle {
    /// The bundle holding WeScan's images and translations.
    ///
    /// Swift Package Manager builds put them in `Bundle.module`; CocoaPods
    /// builds put them in the `document_detection_resources` bundle that the
    /// podspec declares. Upstream WeScan used `Bundle(for:)`, which finds
    /// neither once its code is compiled into this plugin.
    static let documentDetection: Bundle = {
        #if SWIFT_PACKAGE
        return Bundle.module
        #else
        let host = Bundle(for: DocumentDetectionPlugin.self)
        if let url = host.url(forResource: "document_detection_resources", withExtension: "bundle"),
           let bundle = Bundle(url: url) {
            return bundle
        }
        return host
        #endif
    }()
}
