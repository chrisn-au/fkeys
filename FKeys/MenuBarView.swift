import SwiftUI

struct MediaKeyInfo {
    let label: String
    let icon: String
    let action: SystemControls.Action
}

struct MenuBarView: View {
    private let keys: [MediaKeyInfo] = [
        MediaKeyInfo(label: "Bright-", icon: "sun.min",          action: .brightnessDown),
        MediaKeyInfo(label: "Bright+", icon: "sun.max",          action: .brightnessUp),
        MediaKeyInfo(label: "Spaces",  icon: "rectangle.3.group", action: .missionControl),
        MediaKeyInfo(label: "Mute",    icon: "speaker.slash",    action: .toggleMute),
        MediaKeyInfo(label: "Vol-",    icon: "speaker.wave.1",   action: .volumeDown),
        MediaKeyInfo(label: "Vol+",    icon: "speaker.wave.3",   action: .volumeUp),
        MediaKeyInfo(label: "Prev",    icon: "backward.fill",    action: .previousTrack),
        MediaKeyInfo(label: "Play",    icon: "playpause.fill",   action: .playPause),
        MediaKeyInfo(label: "Next",    icon: "forward.fill",     action: .nextTrack),
    ]

    var body: some View {
        HStack(spacing: 6) {
            ForEach(Array(keys.enumerated()), id: \.offset) { _, key in
                MediaKeyButton(info: key)
            }
        }
        .padding(12)
    }
}

struct MediaKeyButton: View {
    let info: MediaKeyInfo
    @State private var isPressed = false

    var body: some View {
        Button(action: {
            SystemControls.perform(info.action)
            isPressed = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                isPressed = false
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: info.icon)
                    .font(.system(size: 16))
                Text(info.label)
                    .font(.system(size: 9, weight: .medium))
            }
            .frame(width: 52, height: 48)
            .background(isPressed ? Color.accentColor : Color.secondary.opacity(0.2))
            .foregroundColor(isPressed ? .white : .primary)
            .cornerRadius(8)
        }
        .buttonStyle(.plain)
    }
}
