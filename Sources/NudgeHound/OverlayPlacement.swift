import AppKit

@MainActor
enum OverlayPlacement {
    static let size = NSSize(width: 380, height: 260)
    private static let margin: CGFloat = 24

    static func frame(leftBy offset: CGFloat = 0) -> NSRect {
        let visible = self.visibleFrame()
        return NSRect(
            x: visible.maxX - self.size.width - self.margin - offset,
            y: visible.minY + self.margin,
            width: self.size.width,
            height: self.size.height
        )
    }

    static func usableWidth() -> CGFloat {
        self.visibleFrame().width - 2 * self.margin
    }

    private static func visibleFrame() -> NSRect {
        (NSScreen.main ?? NSScreen.screens.first)?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
    }
}
