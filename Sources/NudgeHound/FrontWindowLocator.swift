import AppKit
import NudgeHoundCore

@MainActor
enum FrontWindowLocator {
    static let minimum = CGSize(width: 420, height: 320)

    static func frame() -> NSRect? {
        let options: CGWindowListOption = [.optionOnScreenOnly, .excludeDesktopElements]
        guard let raw = CGWindowListCopyWindowInfo(options, kCGNullWindowID) as? [[String: Any]] else {
            return nil
        }
        let picked = FrontWindowPicker.pick(
            raw.compactMap(self.windowInfo),
            frontmostPID: NSWorkspace.shared.frontmostApplication?.processIdentifier,
            ownPID: ProcessInfo.processInfo.processIdentifier,
            minimum: self.minimum
        )
        return picked.map { ScreenGeometry.appKitRect(fromCG: $0, primaryHeight: self.primaryHeight) }
    }

    private static var primaryHeight: CGFloat {
        NSScreen.screens.first?.frame.height ?? 0
    }

    private static func windowInfo(_ entry: [String: Any]) -> WindowInfo? {
        guard
            let pid = entry[kCGWindowOwnerPID as String] as? Int32,
            let layer = entry[kCGWindowLayer as String] as? Int,
            let boundsDict = entry[kCGWindowBounds as String] as? NSDictionary,
            let bounds = CGRect(dictionaryRepresentation: boundsDict)
        else {
            return nil
        }
        return WindowInfo(ownerPID: pid, layer: layer, bounds: bounds)
    }
}
