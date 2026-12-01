import UIKit
import Flutter
import AVKit
import app_links
#if canImport(ActivityKit)
import ActivityKit

@available(iOS 16.1, *)
struct KazumiPlaybackAttributes: ActivityAttributes {
    struct ContentState: Codable, Hashable {
        var episodeTitle: String
        var isPlaying: Bool
        var positionSeconds: Double
        var durationSeconds: Double
        var speed: Double
    }

    var animeTitle: String
    var coverUrl: String
}
#endif

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        // Unclaimed URLs make Flutter replay launch callbacks to legacy plugins,
        // registering flutter_foreground_task's background task twice.
        AppLinks.shared.urlHandledCallBack = { url in
            url.scheme?.lowercased() == "kazumi"
        }
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

        let channel = FlutterMethodChannel(
            name: "com.predidit.kazumi/intent",
            binaryMessenger: engineBridge.applicationRegistrar.messenger()
        )
        channel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            if call.method == "openWithReferer" {
                guard let args = call.arguments else { return }
                if let myArgs = args as? [String: Any],
                   let url = myArgs["url"] as? String,
                   let referer = myArgs["referer"] as? String {
                    self?.openVideoWithReferer(url: url, referer: referer)
                }
                result(nil)
            } else {
                result(FlutterMethodNotImplemented)
            }
        }

        let storageChannel = FlutterMethodChannel(
            name: "com.predidit.kazumi/storage",
            binaryMessenger: engineBridge.applicationRegistrar.messenger()
        )
        storageChannel.setMethodCallHandler { (call: FlutterMethodCall, result: @escaping FlutterResult) in
            if call.method == "getAvailableStorage" {
                do {
                    let attrs = try FileManager.default.attributesOfFileSystem(
                        forPath: NSHomeDirectory()
                    )
                    if let freeSize = attrs[.systemFreeSize] as? Int64 {
                        result(freeSize)
                    } else {
                        result(-1)
                    }
                } catch {
                    result(-1)
                }
            } else {
                result(FlutterMethodNotImplemented)
            }
        }

        let liveActivityChannel = FlutterMethodChannel(
            name: "com.predidit.kazumi/live_activity",
            binaryMessenger: engineBridge.applicationRegistrar.messenger()
        )
        liveActivityChannel.setMethodCallHandler { [weak self] (call: FlutterMethodCall, result: @escaping FlutterResult) in
            if #available(iOS 16.1, *) {
                self?.handleLiveActivityCall(call, result: result)
            } else {
                result(false)
            }
        }
    }
    
    @available(iOS 16.1, *)
    private func handleLiveActivityCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "startPlaybackActivity":
            guard let payload = liveActivityPayload(from: call.arguments) else {
                result(FlutterError(code: "invalid_arguments", message: "Missing playback payload", details: nil))
                return
            }
            startPlaybackActivity(payload, result: result)
        case "updatePlaybackActivity":
            guard let payload = liveActivityPayload(from: call.arguments) else {
                result(FlutterError(code: "invalid_arguments", message: "Missing playback payload", details: nil))
                return
            }
            updatePlaybackActivity(payload, result: result)
        case "endPlaybackActivity":
            endPlaybackActivity(result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    @available(iOS 16.1, *)
    private func liveActivityPayload(from arguments: Any?) -> (KazumiPlaybackAttributes, KazumiPlaybackAttributes.ContentState)? {
        guard let args = arguments as? [String: Any] else { return nil }
        let attributes = KazumiPlaybackAttributes(
            animeTitle: args["animeTitle"] as? String ?? "Kazumi",
            coverUrl: args["coverUrl"] as? String ?? ""
        )
        let state = KazumiPlaybackAttributes.ContentState(
            episodeTitle: args["episodeTitle"] as? String ?? "",
            isPlaying: args["isPlaying"] as? Bool ?? false,
            positionSeconds: (args["positionSeconds"] as? NSNumber)?.doubleValue ?? 0,
            durationSeconds: (args["durationSeconds"] as? NSNumber)?.doubleValue ?? 0,
            speed: (args["speed"] as? NSNumber)?.doubleValue ?? 1
        )
        return (attributes, state)
    }

    @available(iOS 16.1, *)
    private func startPlaybackActivity(
        _ payload: (attributes: KazumiPlaybackAttributes, state: KazumiPlaybackAttributes.ContentState),
        result: @escaping FlutterResult
    ) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else {
            result(false)
            return
        }

        if let activity = Activity<KazumiPlaybackAttributes>.activities.first {
            Task {
                await activity.update(using: payload.state)
                result(true)
            }
            return
        }

        do {
            _ = try Activity<KazumiPlaybackAttributes>.request(
                attributes: payload.attributes,
                contentState: payload.state,
                pushType: nil
            )
            result(true)
        } catch {
            result(FlutterError(code: "activity_start_failed", message: error.localizedDescription, details: nil))
        }
    }

    @available(iOS 16.1, *)
    private func updatePlaybackActivity(
        _ payload: (attributes: KazumiPlaybackAttributes, state: KazumiPlaybackAttributes.ContentState),
        result: @escaping FlutterResult
    ) {
        let activities = Activity<KazumiPlaybackAttributes>.activities
        guard !activities.isEmpty else {
            result(false)
            return
        }
        Task {
            for activity in activities {
                await activity.update(using: payload.state)
            }
            result(true)
        }
    }

    @available(iOS 16.1, *)
    private func endPlaybackActivity(result: @escaping FlutterResult) {
        Task {
            for activity in Activity<KazumiPlaybackAttributes>.activities {
                await activity.end(using: activity.contentState, dismissalPolicy: .immediate)
            }
            result(nil)
        }
    }

    // TODO: ADD VLC SUPPORT
    // VLC can be downloaded from iOS App Store, but don't know how to build selectable app lists, while checking if it is installled.
    // VLC supports more video formats than AVPlayer but does not support referer while AVPlayer does
    private func openVideoWithReferer(url: String, referer: String) {
        guard let videoUrl = URL(string: url) else { return }

        let headers: [String: String] = [
            "Referer": referer,
        ]
        let asset = AVURLAsset(url: videoUrl, options: ["AVURLAssetHTTPHeaderFieldsKey": headers])
        let playerItem = AVPlayerItem(asset: asset)
        let player = AVPlayer(playerItem: playerItem)
        let playerViewController = AVPlayerViewController()
        playerViewController.player = player
        playerViewController.videoGravity = AVLayerVideoGravity.resizeAspect

        // Use UIScene API instead of deprecated keyWindow
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootViewController = windowScene.windows.first?.rootViewController else {
            return
        }

        rootViewController.present(playerViewController, animated: true) {
            playerViewController.player?.play()
        }

//        guard let appURL = URL(string: "vlc-x-callback://x-callback-url/stream?url=" + url) else {
//            return
//        }
//        if UIApplication.shared.canOpenURL(appURL) && referer.isEmpty {
//            UIApplication.shared.open(appURL, options: [:], completionHandler: nil)
//        }
    }
}
