import AppKit
import NudgeHoundCore
import SwiftUI

@MainActor
final class OverlayController {
    private var waiting: [Nudge] = []
    private var panel: NSPanel?
    private var generation = 0

    func present(_ nudge: Nudge) {
        self.waiting.append(nudge)
        if self.panel == nil {
            self.showNext()
        }
    }

    private func showNext() {
        guard !self.waiting.isEmpty else {
            return
        }
        let nudge = self.waiting.removeFirst()
        self.generation += 1
        let shown = self.generation
        let panel = OverlayPanel.make(frame: OverlayPlacement.frame())
        panel.contentView = NSHostingView(rootView: DogView(nudge: nudge) { [weak self] in self?.dismiss(shown) })
        panel.orderFrontRegardless()
        self.panel = panel
        self.scheduleDismiss(shown, after: nudge.urgency.displaySeconds)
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
        panel.orderOut(nil)
        self.panel = nil
        self.showNext()
    }
}
