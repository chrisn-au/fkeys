import WidgetKit
import SwiftUI
import AppIntents

struct FKeysControlWidget: Widget {
    let kind = "FKeysControlWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: SimpleProvider()) { _ in
            FKeysWidgetView()
        }
        .configurationDisplayName("Media Controls")
        .description("Brightness, volume, and playback controls.")
        .supportedFamilies([.systemMedium])
    }
}

struct SimpleProvider: TimelineProvider {
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> Void) {
        completion(SimpleEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<SimpleEntry>) -> Void) {
        completion(Timeline(entries: [SimpleEntry(date: .now)], policy: .never))
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
}

// MARK: - Widget View

struct FKeysWidgetView: View {
    private let topRow: [(icon: String, label: String, action: SystemControls.Action)] = [
        ("sun.min", "Bright-", .brightnessDown),
        ("sun.max", "Bright+", .brightnessUp),
        ("rectangle.3.group", "Spaces", .missionControl),
        ("speaker.slash", "Mute", .toggleMute),
        ("speaker.wave.1", "Vol-", .volumeDown),
    ]
    private let bottomRow: [(icon: String, label: String, action: SystemControls.Action)] = [
        ("speaker.wave.3", "Vol+", .volumeUp),
        ("backward.fill", "Prev", .previousTrack),
        ("playpause.fill", "Play", .playPause),
        ("forward.fill", "Next", .nextTrack),
    ]

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                ForEach(Array(topRow.enumerated()), id: \.offset) { _, item in
                    WidgetButton(icon: item.icon, label: item.label, action: item.action)
                }
            }
            HStack(spacing: 8) {
                ForEach(Array(bottomRow.enumerated()), id: \.offset) { _, item in
                    WidgetButton(icon: item.icon, label: item.label, action: item.action)
                }
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

struct WidgetButton: View {
    let icon: String
    let label: String
    let action: SystemControls.Action

    var body: some View {
        Button(intent: FKeysIntent(action: action.rawValue)) {
            VStack(spacing: 2) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                Text(label)
                    .font(.system(size: 9, weight: .medium))
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .buttonStyle(.plain)
    }
}
