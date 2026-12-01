import ActivityKit
import Foundation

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
