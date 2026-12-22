import AppKit
import NudgeHoundCore

@MainActor
enum OverlayPlacement {
    static let size = NSSize(width: 380, height: 360)
    static let besideSize = NSSize(width: 560, height: 200)

    static func bubbleBeside(_ stage: EscalationStage?) -> Bool {
        stage == .sitsOnWindow
    }

    static func size(for stage: EscalationStage?) -> NSSize {
        self.bubbleBeside(stage) ? self.besideSize : self.size
    }
    private static let margin: CGFloat = 24

    static func frame() -> NSRect {
        let visible = (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        return NSRect(
            x: visible.maxX - self.size.width - self.margin,
            y: visible.minY + self.margin,
            width: self.size.width,
            height: self.size.height
        )
    }
}
