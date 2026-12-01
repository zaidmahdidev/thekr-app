import Flutter
import UIKit
import AVFoundation

@main
@objc class AppDelegate: FlutterAppDelegate, AVAudioPlayerDelegate {
  // Listening to a muezzin's voice before choosing it for the athan: the same
  // channel as on Android ("thekr/athan_preview", `play` / `stop`, and
  // `completed` sent back), playing the .caf the notification will use.
  private var athanPlayer: AVAudioPlayer?
  private var athanPlaying: String?
  private var athanChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let controller = window?.rootViewController as? FlutterViewController {
      let channel = FlutterMethodChannel(
        name: "thekr/athan_preview",
        binaryMessenger: controller.binaryMessenger
      )
      channel.setMethodCallHandler { [weak self] call, result in
        guard let self = self else { result(nil); return }
        self.handleAthanPreview(call, result)
      }
      athanChannel = channel
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private func handleAthanPreview(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "play":
      guard
        let args = call.arguments as? [String: Any],
        let raw = args["raw"] as? String,
        let url = Bundle.main.url(forResource: raw, withExtension: "caf")
      else {
        result(FlutterError(code: "missing_sound", message: "No such sound", details: nil))
        return
      }
      stopAthanPreview()
      do {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playback)
        try session.setActive(true)
        let player = try AVAudioPlayer(contentsOf: url)
        player.delegate = self
        athanPlayer = player
        athanPlaying = raw
        player.play()
        result(nil)
      } catch {
        result(FlutterError(code: "cannot_play", message: error.localizedDescription, details: nil))
      }
    case "stop":
      stopAthanPreview()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func stopAthanPreview() {
    athanPlayer?.stop()
    athanPlayer = nil
    athanPlaying = nil
  }

  func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
    let name = athanPlaying
    stopAthanPreview()
    athanChannel?.invokeMethod("completed", arguments: name)
  }
}
