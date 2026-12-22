import AppKit
import NudgeHoundCore

@MainActor
enum StatusMenu {
    static func install(runtime: AppRuntime) -> NSStatusItem {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.autosaveName = "NudgeHound"
        item.button?.image = NSImage(systemSymbolName: "pawprint.fill", accessibilityDescription: "NudgeHound")
        item.menu = self.menu(for: runtime)
        return item
    }

    private static func menu(for runtime: AppRuntime) -> NSMenu {
        let menu = NSMenu()
        for kind in NudgeKind.allCases {
            menu.addItem(self.item("Try: \(kind.menuTitle)") { runtime.tryNudge(kind) })
        }
        for pose in NudgePose.allCases {
            menu.addItem(self.item("Try pose: \(pose.menuTitle)") { runtime.tryPose(pose) })
        }
        menu.addItem(self.item("Try: Knock (stays until clicked)") { runtime.tryKnock() })
        menu.addItem(self.item("Dismiss dog") { runtime.dismissDog() })
        menu.addItem(.separator())
        menu.addItem(self.item("Snooze for an hour") { runtime.snoozeForAnHour() })
        menu.addItem(self.item("Resume nudges") { runtime.resume() })
        menu.addItem(self.toggle("Polite mode (no puddle)", on: runtime.polite) { runtime.togglePolite() })
        menu.addItem(.separator())
        menu.addItem(self.item("Copy curl example") { runtime.copyCurlExample() })
        menu.addItem(self.item("Open drop folder") { runtime.openDropFolder() })
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit NudgeHound", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        return menu
    }

    private static func toggle(_ title: String, on: Bool, _ flip: @escaping @MainActor () -> Bool) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: #selector(MenuActionTarget.fire), keyEquivalent: "")
        item.state = on ? .on : .off
        let target = MenuActionTarget { [weak item] in
            item?.state = flip() ? .on : .off
        }
        item.target = target
        item.representedObject = target
        return item
    }

    private static func item(_ title: String, _ handler: @escaping @MainActor () -> Void) -> NSMenuItem {
        let target = MenuActionTarget(handler)
        let item = NSMenuItem(title: title, action: #selector(MenuActionTarget.fire), keyEquivalent: "")
        item.target = target
        item.representedObject = target
        return item
    }
}
