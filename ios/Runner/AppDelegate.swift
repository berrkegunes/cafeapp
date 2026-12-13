import Flutter
import UIKit
import GoogleMaps // 1. Bu satır eklendi

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // 2. API Key tanımlaması buraya eklendi
    GMSServices.provideAPIKey("AIzaSyCHQCVRJoYa6Bqu5wdGMJKgASCAGeGcKFE") 
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}