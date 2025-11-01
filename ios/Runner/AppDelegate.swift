import UIKit
import Flutter
import workmanager_apple
// import home_widget  // Disabled until widget feature is enabled

@main
@objc class AppDelegate: FlutterAppDelegate {
  // Deep link storage (matches Android pattern)
  private var deepLink: String?
  private var methodChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Configure background fetch for widget updates (2 hour interval)
    // This ensures updates happen between 2am-4am without excessive battery usage
    // DISABLED: Widget functionality is not yet enabled
    // application.setMinimumBackgroundFetchInterval(TimeInterval(60 * 120))
    
    // Register WorkManager plugin callback for background isolate
    // DISABLED: WorkManager is only used for widget functionality which is currently disabled
    // Re-enable this when iOS widgets are implemented
    /*
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in
      GeneratedPluginRegistrant.register(with: registry)
    }
    */
    
    // Register HomeWidget background worker for iOS 17+ (if available)
    // DISABLED: Widget functionality is not yet enabled
    /*
    if #available(iOS 17, *) {
      HomeWidgetBackgroundWorker.setPluginRegistrantCallback { registry in
        GeneratedPluginRegistrant.register(with: registry)
      }
    }
    */
    
    if #available(iOS 10.0, *) {  // for flutter_local_notifications
      UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    }

    let result = super.application(application, didFinishLaunchingWithOptions: launchOptions)

    // Set up MethodChannel after super call when FlutterEngine is ready
    // This matches Android's configureFlutterEngine pattern
    if let controller = window?.rootViewController as? FlutterViewController {
      methodChannel = FlutterMethodChannel(
        name: "me.remem.web",
        binaryMessenger: controller.binaryMessenger
      )

      methodChannel?.setMethodCallHandler { [weak self] (call, result) in
        guard let self = self else {
          result(FlutterError(code: "UNAVAILABLE", message: "AppDelegate not available", details: nil))
          return
        }

        switch call.method {
        case "initiallyLaunchedFromDeepLink":
          NSLog("iOS: MethodChannel returning deepLink: \(self.deepLink ?? "nil")")
          result(self.deepLink)
          self.deepLink = nil
        default:
          result(FlutterMethodNotImplemented)
        }
      }

      NSLog("iOS: MethodChannel configured successfully")
    } else {
      NSLog("iOS: ERROR - FlutterViewController not available - MethodChannel NOT configured")
    }

    return result
  }

  // Handle universal links (matches Android's handleIntent for ACTION_VIEW)
  override func application(
    _ application: UIApplication,
    continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
  ) -> Bool {
    // Check if this is a universal link
    if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
       let url = userActivity.webpageURL {
      deepLink = url.absoluteString
      NSLog("iOS: Universal link captured: \(deepLink ?? "nil")")
      return true
    }

    return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
  }
}
