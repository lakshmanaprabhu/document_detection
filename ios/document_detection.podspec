#
# CocoaPods build of the plugin. Swift Package Manager builds use
# document_detection/Package.swift instead; both compile the same sources.
#
Pod::Spec.new do |s|
  s.name             = 'document_detection'
  s.version          = '0.1.0'
  s.summary          = 'Scan documents with automatic edge detection.'
  s.description      = <<-DESC
Flutter plugin that scans documents from the camera or the photo library,
detects their edges and saves a cropped, perspective-corrected image.
The iOS scanner is built on WeScan 3.0.0 (MIT), included in this pod.
                       DESC
  s.homepage         = 'https://github.com/lakshmanaprabhu/document_detection'
  s.license          = { :type => 'MIT', :file => '../LICENSE' }
  s.author           = { 'Lakshmanaprabhu R' => 'https://github.com/lakshmanaprabhu' }
  s.source           = { :path => '.' }
  s.source_files     = 'document_detection/Sources/document_detection/**/*.swift'
  s.resource_bundles = {
    'document_detection_resources' => [
      'document_detection/Sources/document_detection/Resources/**/*.{png,strings}',
    ],
    'document_detection_privacy' => [
      'document_detection/Sources/document_detection/PrivacyInfo.xcprivacy',
    ],
  }
  s.dependency 'Flutter'
  s.platform = :ios, '15.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.0'
end
