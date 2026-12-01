import ActivityKit
import SwiftUI
import WidgetKit

@main
struct KazumiLiveActivityBundle: WidgetBundle {
    var body: some Widget {
        KazumiLiveActivity()
    }
}

@available(iOS 16.1, *)
struct KazumiLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: KazumiPlaybackAttributes.self) { context in
            LockScreenPlaybackView(
                attributes: context.attributes,
                state: context.state
            )
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label(context.state.isPlaying ? "播放中" : "已暂停",
                          systemImage: context.state.isPlaying ? "play.fill" : "pause.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(context.state.isPlaying ? Color.green : Color.secondary)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(formattedTime(context.state.positionSeconds))
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                DynamicIslandExpandedRegion(.center) {
                    VStack(spacing: 3) {
                        Text(context.attributes.animeTitle)
                            .font(.headline)
                            .lineLimit(1)
                        Text(context.state.episodeTitle)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 6) {
                        ProgressView(value: context.state.progress)
                            .tint(.orange)
                        HStack {
                            Text(formattedTime(context.state.positionSeconds))
                            Spacer()
                            Text(formattedTime(context.state.durationSeconds))
                        }
                        .font(.caption2.monospacedDigit())
                        .foregroundStyle(.secondary)
                    }
                }
            } compactLeading: {
                Image(systemName: context.state.isPlaying ? "play.fill" : "pause.fill")
                    .foregroundStyle(context.state.isPlaying ? Color.green : Color.secondary)
            } compactTrailing: {
                Text(formattedTime(context.state.positionSeconds))
                    .font(.caption2.monospacedDigit())
                    .lineLimit(1)
            } minimal: {
                Image(systemName: context.state.isPlaying ? "play.fill" : "pause.fill")
                    .foregroundStyle(context.state.isPlaying ? Color.green : Color.secondary)
            }
        }
    }

    private func formattedTime(_ seconds: Double) -> String {
        KazumiPlaybackTimeFormatter.string(from: seconds)
    }
}

@available(iOS 16.1, *)
private struct LockScreenPlaybackView: View {
    let attributes: KazumiPlaybackAttributes
    let state: KazumiPlaybackAttributes.ContentState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(.orange.gradient)
                    .frame(width: 46, height: 46)
                    .overlay {
                        Image(systemName: "play.rectangle.fill")
                            .font(.title3)
                            .foregroundStyle(.white)
                    }

                VStack(alignment: .leading, spacing: 3) {
                    Text(attributes.animeTitle)
                        .font(.headline)
                        .lineLimit(1)
                    Text(state.episodeTitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 8)

                Label(state.isPlaying ? "播放中" : "已暂停",
                      systemImage: state.isPlaying ? "play.fill" : "pause.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(state.isPlaying ? Color.green : Color.secondary)
                    .labelStyle(.titleAndIcon)
            }

            ProgressView(value: state.progress)
                .tint(.orange)

            HStack {
                Text(KazumiPlaybackTimeFormatter.string(from: state.positionSeconds))
                Spacer()
                Text(KazumiPlaybackTimeFormatter.string(from: state.durationSeconds))
            }
            .font(.caption.monospacedDigit())
            .foregroundStyle(.secondary)
        }
        .padding(16)
        .activityBackgroundTint(Color.black.opacity(0.72))
        .activitySystemActionForegroundColor(.white)
    }
}

@available(iOS 16.1, *)
private extension KazumiPlaybackAttributes.ContentState {
    var progress: Double {
        guard durationSeconds > 0 else { return 0 }
        return min(max(positionSeconds / durationSeconds, 0), 1)
    }
}

private enum KazumiPlaybackTimeFormatter {
    static func string(from seconds: Double) -> String {
        let totalSeconds = max(0, Int(seconds.rounded()))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }
}
