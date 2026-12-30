import Flutter
import UIKit

class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    if let url = connectionOptions.urlContexts.first?.url {
      (UIApplication.shared.delegate as? AppDelegate)?.handleIncomingUrl(url)
    } else if let activity = connectionOptions.userActivities.first(where: { $0.webpageURL != nil }),
              let url = activity.webpageURL {
      (UIApplication.shared.delegate as? AppDelegate)?.handleIncomingUrl(url)
    }
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    if let url = URLContexts.first?.url {
      (UIApplication.shared.delegate as? AppDelegate)?.handleIncomingUrl(url)
    }
  }

  override func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
    super.scene(scene, continue: userActivity)
    if let url = userActivity.webpageURL {
      (UIApplication.shared.delegate as? AppDelegate)?.handleIncomingUrl(url)
    }
  }
}
