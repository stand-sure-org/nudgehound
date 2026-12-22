import AppKit
import NudgeHoundCore
import SwiftUI

@MainActor
final class OverlayController {
    private var waiting = NudgeQueue()
    private var escalations: Escalations
    private let quiet: any QuietPolicy
    private var panel: NSPanel?
    private var showing: Nudge?
    private var scene: StageScene?
    private var generation = 0
    var polite = false

    init(escalations: Escalations, quiet: any QuietPolicy) {
        self.escalations = escalations
        self.quiet = quiet
    }

    func present(_ nudge: Nudge) {
        self.escalations.presented(nudge)
        self.waiting.push(nudge)
        if self.panel == nil {
            self.showNext()
        }
    }

    func dismissCurrent() {
        self.dismiss(self.generation, reason: .menu)
    }

    func recall(id: String) {
        self.waiting.remove(id: id)
        self.escalations.forget(id: id)
        if self.showing?.id == id {
            self.dismiss(self.generation, reason: .recalled)
        }
    }

    private func showNext() {
        guard let nudge = self.waiting.pop() else {
            return
        }
        self.generation += 1
        let shown = self.generation
        let panel = OverlayPanel.make(frame: OverlayPlacement.frame())
        let stage = nudge.escalation?.stage.rendered(polite: self.polite)
        let wiggleAfter = self.escalations.wiggleDelay(for: nudge)
        panel.contentView = FixedHostingView.make(DogView(nudge: nudge, stage: stage, wiggleAfter: wiggleAfter) { [weak self] in
            self?.dismiss(shown, reason: .clicked)
        })
        let scene = StageScene(stage: stage, dogPanel: panel)
        scene.place()
        panel.orderFrontRegardless()
        self.panel = panel
        self.showing = nudge
        self.scene = scene
        if scene.followsWindow {
            self.follow(shown)
        }
        let otherwise = nudge.urgency.displaySeconds
        if let seconds = stage.map({ $0.displaySeconds(otherwise: otherwise) }) ?? otherwise {
            self.scheduleDismiss(shown, after: seconds)
        }
    }

    private func follow(_ shown: Int) {
        Task { [weak self] in
            while true {
                try? await Task.sleep(for: .seconds(1))
                guard let self, shown == self.generation, let scene = self.scene else {
                    return
                }
                scene.place()
            }
        }
    }

    private func scheduleDismiss(_ shown: Int, after seconds: Double) {
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            self?.dismiss(shown, reason: .timedOut)
        }
    }

    private func dismiss(_ shown: Int, reason: DismissReason) {
        guard shown == self.generation, let panel = self.panel, let nudge = self.showing else {
            return
        }
        panel.orderOut(nil)
        self.scene?.close()
        self.panel = nil
        self.showing = nil
        self.scene = nil
        if let ticket = self.escalations.left(nudge, reason: reason) {
            self.scheduleReturn(ticket)
        }
        self.showNext()
    }

    private func scheduleReturn(_ ticket: ReturnTicket) {
        Task { [weak self] in
            try? await Task.sleep(for: .seconds(ticket.delay))
            self?.returnDue(ticket.token)
        }
    }

    private func returnDue(_ token: Int) {
        switch self.escalations.due(token, quiet: self.quiet, at: Date()) {
        case let .present(nudge):
            self.present(nudge)
        case let .wait(ticket):
            self.scheduleReturn(ticket)
        case .gone:
            break
        }
    }
}
