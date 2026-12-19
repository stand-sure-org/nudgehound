import AppKit
import NudgeHoundCore
import SwiftUI

@MainActor
final class OverlayController {
    private var waiting = NudgeQueue()
    private var panel: NSPanel?
    private var generation = 0
    private let hopper = KnockHopper()

    func present(_ nudge: Nudge) {
        self.waiting.push(nudge)
        if self.panel == nil {
            self.showNext()
        }
    }

    func dismissCurrent() {
        self.dismiss(self.generation)
    }

    private func showNext() {
        guard let nudge = self.waiting.pop() else {
            return
        }
        self.generation += 1
        let shown = self.generation
        let panel = OverlayPanel.make(frame: OverlayPlacement.frame())
        panel.contentView = NSHostingView(rootView: DogView(nudge: nudge) { [weak self] in self?.dismiss(shown) })
        panel.orderFrontRegardless()
        self.panel = panel
        self.startTiming(nudge, shown: shown, on: panel)
    }

    private func startTiming(_ nudge: Nudge, shown: Int, on panel: NSPanel) {
        if nudge.urgency.knocks {
            self.hopper.start(moving: panel)
        }
        if let seconds = nudge.urgency.displaySeconds {
            self.scheduleDismiss(shown, after: seconds)
        }
    }

    private func scheduleDismiss(_ shown: Int, after seconds: Double) {
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            self?.dismiss(shown)
        }
    }

    private func dismiss(_ shown: Int) {
        guard shown == self.generation, let panel = self.panel else {
            return
        }
        self.hopper.stop()
        panel.orderOut(nil)
        self.panel = nil
        self.showNext()
    }
}
