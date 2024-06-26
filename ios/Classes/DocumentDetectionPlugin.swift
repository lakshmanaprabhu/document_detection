import Flutter
import UIKit

public class DocumentDetectionPlugin: NSObject, FlutterPlugin {
    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "document_detection", binaryMessenger: registrar.messenger())
        let instance = DocumentDetectionPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }
    
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        
        var saveTo = ""
        if let args = call.arguments as? Dictionary<String, Any> {
            saveTo = args["save_to"] as? String ?? ""
        }
        
        
        switch call.method {
        case "getPlatformVersion":
            result("iOS " + UIDevice.current.systemVersion)
            
        case "scan_document":
            if let viewController = UIApplication.shared.delegate?.window??.rootViewController as? FlutterViewController {
                let destinationViewController = HomeViewController()
                destinationViewController.setParams(saveTo: saveTo, canUseGallery: false)
                destinationViewController._result = result
                viewController.present(destinationViewController,animated: true,completion: nil);
            }
        case "open_from_gallery":
            if let viewController = UIApplication.shared.delegate?.window??.rootViewController as? FlutterViewController {
                let destinationViewController = HomeViewController()
                destinationViewController.setParams(saveTo: saveTo, canUseGallery: true)
                destinationViewController._result = result
                destinationViewController.selectPhoto();
            }
        default:
            result(FlutterMethodNotImplemented)
        }
    }
}
