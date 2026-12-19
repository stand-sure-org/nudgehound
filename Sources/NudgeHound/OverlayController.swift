import AppKit
import NudgeHoundCore
import SwiftUI

@MainActor
final class OverlayController {
    private var waiting = NudgeQueue()
    private var panel: NSPanel?
    private var showing: Nudge?
    private var generation = 0

    func present(_ nudge: Nudge) {
        self.waiting.push(nudge)
        if self.panel == nil {
            self.showNext()
        }
    }

    func dismissCurrent() {
        self.dismiss(self.generation)
    }

    func recall(id: String) {
        self.waiting.remove(id: id)
        if self.showing?.id == id {
            self.dismissCurrent()
        }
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
        self.showing = nudge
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
        panel.orderOut(nil)
        self.panel = nil
        self.showing = nil
        self.showNext()
    }
}
