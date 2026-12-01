import UIKit
import Flutter
import MessageUI
import flutter_local_notifications
import FirebaseAuth

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // This is required to make any communication available in the action isolate.
    FlutterLocalNotificationsPlugin.setPluginRegistrantCallback { (registry) in
        GeneratedPluginRegistrant.register(with: registry)
    }
    
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().delegate = self as UNUserNotificationCenterDelegate
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ScreenCaptureAttemptsStreamHandler") {
      ScreenCaptureAttemptsStreamHandler.register(with: registrar)
    }

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "SmsComposer") {
      SmsComposerApiSetup.setUp(binaryMessenger: registrar.messenger(), api: SmsComposer())
    }
  }

  // Handle Firebase Auth / reCAPTCHA and other OAuth redirects (e.g., com.googleusercontent.apps callbacks)
  override func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
    if Auth.auth().canHandle(url) {
      return true
    }

    return super.application(app, open: url, options: options)
  }
}

class ScreenCaptureAttemptsStreamHandler: NSObject, FlutterStreamHandler {
  private var observers: [NSObjectProtocol] = []

  static func register(with registrar: FlutterPluginRegistrar) {
    FlutterEventChannel(
      name: "church_admin/screen_capture_attempts",
      binaryMessenger: registrar.messenger()
    ).setStreamHandler(ScreenCaptureAttemptsStreamHandler())
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    observers = [
      NotificationCenter.default.addObserver(
        forName: UIApplication.userDidTakeScreenshotNotification,
        object: nil,
        queue: .main
      ) { _ in events("screenshot") },
      NotificationCenter.default.addObserver(
        forName: UIScreen.capturedDidChangeNotification,
        object: nil,
        queue: .main
      ) { notification in
        if (notification.object as? UIScreen)?.isCaptured == true {
          events("screen_recording")
        }
      },
    ]

    let isAlreadyCaptured = UIApplication.shared.connectedScenes.contains {
      ($0 as? UIWindowScene)?.screen.isCaptured == true
    }

    if isAlreadyCaptured {
      events("screen_recording")
    }

    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    observers.forEach { NotificationCenter.default.removeObserver($0) }
    observers = []

    return nil
  }
}

@MainActor
final class SmsComposer: NSObject, SmsComposerApi, MFMessageComposeViewControllerDelegate {
  private var pendingCompose: CheckedContinuation<SmsComposeResult, Error>?

  func composeSms(phone: String, message: String) async throws -> SmsComposeResult {
    guard MFMessageComposeViewController.canSendText() else {
      throw PigeonError(
        code: "device_not_capable",
        message: "This device cannot send text messages.",
        details: nil
      )
    }

    let isAlreadyComposing = pendingCompose != nil

    guard !isAlreadyComposing, let presenter = topViewController() else {
      throw PigeonError(
        code: "cannot_present",
        message: "The message sheet cannot be shown now.",
        details: nil
      )
    }

    let controller = MFMessageComposeViewController()
    controller.recipients = [phone]
    controller.body = message
    controller.messageComposeDelegate = self
    // A swipe-down would close the sheet without calling the delegate and
    // leave the Dart call waiting forever.
    controller.isModalInPresentation = true

    return try await withCheckedThrowingContinuation { continuation in
      pendingCompose = continuation
      presenter.present(controller, animated: true)
    }
  }

  func canSendSms() async throws -> Bool {
    MFMessageComposeViewController.canSendText()
  }

  func messageComposeViewController(
    _ controller: MFMessageComposeViewController,
    didFinishWith result: MessageComposeResult
  ) {
    let composeResult: SmsComposeResult =
      switch result {
      case .sent: .sent
      case .cancelled: .cancelled
      default: .failed
      }

    controller.dismiss(animated: true)
    pendingCompose?.resume(returning: composeResult)
    pendingCompose = nil
  }

  private func topViewController() -> UIViewController? {
    let keyWindow = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap(\.windows)
      .first(where: \.isKeyWindow)
    var top = keyWindow?.rootViewController

    while let presented = top?.presentedViewController {
      top = presented
    }

    return top
  }
}
