import AppKit

struct SystemControls {

    // MARK: Volume (AppleScript – works without Accessibility permissions)

    static func volumeUp() {
        runAppleScript("set volume output volume ((output volume of (get volume settings)) + 6)")
    }

    static func volumeDown() {
        runAppleScript("set volume output volume ((output volume of (get volume settings)) - 6)")
    }

    static func toggleMute() {
        runAppleScript("""
            set isMuted to output muted of (get volume settings)
            if isMuted then
                set volume without output muted
            else
                set volume with output muted
            end if
        """)
    }

    // MARK: Brightness (CoreDisplay private framework – loaded dynamically)

    private static let coreDisplayHandle: UnsafeMutableRawPointer? = {
        dlopen("/System/Library/Frameworks/CoreDisplay.framework/CoreDisplay", RTLD_LAZY)
    }()

    private typealias GetBrightnessFn = @convention(c) (CGDirectDisplayID) -> Double
    private typealias SetBrightnessFn = @convention(c) (CGDirectDisplayID, Double) -> Void

    static func brightnessUp() {
        guard let h = coreDisplayHandle,
              let getSym = dlsym(h, "CoreDisplay_Display_GetUserBrightness"),
              let setSym = dlsym(h, "CoreDisplay_Display_SetUserBrightness") else { return }
        let get = unsafeBitCast(getSym, to: GetBrightnessFn.self)
        let set = unsafeBitCast(setSym, to: SetBrightnessFn.self)
        let current = get(CGMainDisplayID())
        set(CGMainDisplayID(), min(1.0, current + 0.0625))
    }

    static func brightnessDown() {
        guard let h = coreDisplayHandle,
              let getSym = dlsym(h, "CoreDisplay_Display_GetUserBrightness"),
              let setSym = dlsym(h, "CoreDisplay_Display_SetUserBrightness") else { return }
        let get = unsafeBitCast(getSym, to: GetBrightnessFn.self)
        let set = unsafeBitCast(setSym, to: SetBrightnessFn.self)
        let current = get(CGMainDisplayID())
        set(CGMainDisplayID(), max(0.0, current - 0.0625))
    }

    // MARK: Mission Control

    static func missionControl() {
        let url = URL(fileURLWithPath: "/System/Applications/Mission Control.app")
        NSWorkspace.shared.openApplication(at: url, configuration: .init())
    }

    // MARK: Media (HID event simulation – needs Accessibility permission)

    static func playPause() { postMediaKey(16) }
    static func previousTrack() { postMediaKey(20) }
    static func nextTrack() { postMediaKey(19) }

    // MARK: Helpers

    private static func runAppleScript(_ source: String) {
        DispatchQueue.global(qos: .userInitiated).async {
            NSAppleScript(source: source)?.executeAndReturnError(nil)
        }
    }

    private static func postMediaKey(_ key: Int32) {
        for down in [true, false] {
            let flags = Int32(down ? 0xa : 0xb)
            let data1 = Int((key << 16) | (flags << 8))
            let event = NSEvent.otherEvent(
                with: .systemDefined,
                location: .zero,
                modifierFlags: NSEvent.ModifierFlags(rawValue: UInt(flags << 8)),
                timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: 0,
                context: nil,
                subtype: 8,
                data1: data1,
                data2: -1
            )
            event?.cgEvent?.post(tap: .cgSessionEventTap)
        }
    }
}

// MARK: - Notification-based control (for widget → app communication)

extension SystemControls {
    enum Action: String, CaseIterable {
        case volumeUp, volumeDown, toggleMute
        case brightnessUp, brightnessDown
        case missionControl
        case playPause, previousTrack, nextTrack
    }

    static let notificationName = "com.fkeys.action"

    static func postAction(_ action: Action) {
        DistributedNotificationCenter.default().postNotificationName(
            NSNotification.Name(notificationName),
            object: action.rawValue,
            userInfo: nil,
            deliverImmediately: true
        )
    }

    static func perform(_ action: Action) {
        switch action {
        case .volumeUp: volumeUp()
        case .volumeDown: volumeDown()
        case .toggleMute: toggleMute()
        case .brightnessUp: brightnessUp()
        case .brightnessDown: brightnessDown()
        case .missionControl: missionControl()
        case .playPause: playPause()
        case .previousTrack: previousTrack()
        case .nextTrack: nextTrack()
        }
    }
}
