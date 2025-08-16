import UIKit
import Flutter
import workmanager_apple
import home_widget

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Configure background fetch for widget updates (2 hour interval)
    // This ensures updates happen between 2am-4am without excessive battery usage
    application.setMinimumBackgroundFetchInterval(TimeInterval(60 * 120))
    
    // Register WorkManager plugin callback for background isolate
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    
    // Register HomeWidget background worker for iOS 17+ (if available)
    if #available(iOS 17, *) {
      HomeWidgetBackgroundWorker.setPluginRegistrantCallback { registry in
        GeneratedPluginRegistrant.register(with: registry)
      }
    }
    
    if #available(iOS 10.0, *) {  // for flutter_local_notifications
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
