import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var platformChannel: FlutterMethodChannel?
  private var pendingInitialLink: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    if let url = launchOptions?[.url] as? URL {
      pendingInitialLink = url.absoluteString
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BrdyschPlatformPlugin") {
      let channel = FlutterMethodChannel(
        name: "brdysch_cards/platform",
        binaryMessenger: registrar.messenger()
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard let self else {
          result(nil)
          return
        }
        switch call.method {
        case "getInitialLink":
          let link = self.pendingInitialLink
          self.pendingInitialLink = nil
          result(link)
        case "shareFile":
          guard let args = call.arguments as? [String: Any],
                let path = args["path"] as? String else {
            result(false)
            return
          }
          let url = URL(fileURLWithPath: path)
          self.presentShareSheet(items: [url], result: result)
        case "shareText":
          guard let args = call.arguments as? [String: Any],
                let text = args["text"] as? String else {
            result(false)
            return
          }
          self.presentShareSheet(items: [text], result: result)
        default:
          result(FlutterMethodNotImplemented)
        }
      }
      self.platformChannel = channel
    }
  }

  func handleIncomingUrl(_ url: URL) {
    let urlString = url.absoluteString
    if let channel = platformChannel {
      DispatchQueue.main.async {
        channel.invokeMethod("onDeepLink", arguments: urlString)
      }
    } else {
      pendingInitialLink = urlString
    }
  }

  private func presentShareSheet(items: [Any], result: @escaping FlutterResult) {
    DispatchQueue.main.async {
      guard let rootVc = self.topViewController() else {
        result(false)
        return
      }
      let activityVc = UIActivityViewController(activityItems: items, applicationActivities: nil)
      if let popover = activityVc.popoverPresentationController {
        popover.sourceView = rootVc.view
        popover.sourceRect = CGRect(
          x: rootVc.view.bounds.midX,
          y: rootVc.view.bounds.midY,
          width: 0,
          height: 0
        )
        popover.permittedArrowDirections = []
      }
      rootVc.present(activityVc, animated: true) {
        result(true)
      }
    }
  }

  private func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .filter { $0.activationState == .foregroundActive || $0.activationState == .foregroundInactive }
    let window = scenes.flatMap { $0.windows }.first(where: { $0.isKeyWindow })
      ?? scenes.flatMap { $0.windows }.first
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}
