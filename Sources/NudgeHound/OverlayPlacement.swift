import AppKit
import NudgeHoundCore

@MainActor
enum OverlayPlacement {
    private static let margin: CGFloat = 24

    static func frame(for stage: EscalationStage? = nil) -> NSRect {
        let size = StagePlacement.dogSize(for: stage)
        let visible = (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        return NSRect(
            x: visible.maxX - size.width - self.margin,
            y: visible.minY + self.margin,
            width: size.width,
            height: size.height
        )
    }
}
