import AppKit
import NudgeHoundCore

@MainActor
final class KnockHopper {
    private static let spots = 5
    private static let pause: Duration = .milliseconds(1100)
    private var task: Task<Void, Never>?

    func start(moving panel: NSPanel) {
        self.stop()
        let route = HopSpots.route(through: self.offsets())
        self.task = Task { [weak panel] in
            var step = 0
            while !Task.isCancelled, let panel {
                try? await Task.sleep(for: Self.pause)
                step = (step + 1) % route.count
                Self.hop(panel, to: CGFloat(route[step]))
            }
        }
    }

    func stop() {
        self.task?.cancel()
        self.task = nil
    }

    private func offsets() -> [Double] {
        HopSpots.offsets(
            span: Double(OverlayPlacement.usableWidth()),
            width: Double(OverlayPlacement.size.width),
            count: Self.spots
        )
    }

    private static func hop(_ panel: NSPanel, to offset: CGFloat) {
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.45
            context.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
            panel.animator().setFrame(OverlayPlacement.frame(leftBy: offset), display: true)
        }
    }
}
