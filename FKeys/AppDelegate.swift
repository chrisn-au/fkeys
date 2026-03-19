import AppKit
import SwiftUI
import ServiceManagement

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon
        NSApp.setActivationPolicy(.accessory)

        // Register as login item
        try? SMAppService.mainApp.register()

        // Create status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "keyboard", accessibilityDescription: "Function Keys")
            button.action = #selector(togglePopover)
            button.target = self
        }

        // Create popover with function keys view
        popover = NSPopover()
        popover.contentSize = NSSize(width: 548, height: 72)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: MenuBarView())

        // Listen for widget actions via DistributedNotificationCenter
        DistributedNotificationCenter.default().addObserver(
            self,
            selector: #selector(handleWidgetAction(_:)),
            name: NSNotification.Name(SystemControls.notificationName),
            object: nil
        )
    }

    @objc func togglePopover() {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            NSApp.activate(ignoringOtherApps: true)
        }
    }

    @objc func handleWidgetAction(_ notification: Notification) {
        guard let actionName = notification.object as? String,
              let action = SystemControls.Action(rawValue: actionName) else { return }
        SystemControls.perform(action)
    }
}
