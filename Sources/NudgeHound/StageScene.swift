import AppKit
import NudgeHoundCore
import SwiftUI

@MainActor
final class StageScene {
    private let stage: EscalationStage?
    private let dogPanel: NSPanel
    private var printsPanel: NSPanel?
    private var window: NSRect?
    private var placed = false

    init(stage: EscalationStage?, dogPanel: NSPanel) {
        self.stage = stage
        self.dogPanel = dogPanel
    }

    var followsWindow: Bool {
        self.stage.map { $0 > .returns } ?? false
    }

    func place() {
        let window = self.followsWindow ? FrontWindowLocator.frame() : nil
        guard !self.placed || window != self.window else {
            return
        }
        self.placed = true
        self.window = window
        self.dogPanel.setFrame(self.dogFrame(window), display: true)
        self.placePrints(window)
    }

    func close() {
        self.printsPanel?.orderOut(nil)
        self.printsPanel = nil
    }

    private func dogFrame(_ window: NSRect?) -> NSRect {
        let visible = window.flatMap(self.visibleFrame)
        let staged = StagePlacement.dogFrame(stage: self.stage, window: window, visible: visible)
        return staged ?? OverlayPlacement.frame(for: self.stage)
    }

    private func visibleFrame(containing window: NSRect) -> NSRect? {
        NSScreen.screens.first { $0.frame.intersects(window) }?.visibleFrame
    }

    private func placePrints(_ window: NSRect?) {
        guard self.stage == .pawPrints, let window else {
            self.close()
            return
        }
        let panel = self.printsPanel ?? self.makePrintsPanel()
        panel.setFrame(window, display: true)
        panel.orderFrontRegardless()
        self.dogPanel.orderFrontRegardless()
    }

    private func makePrintsPanel() -> NSPanel {
        let panel = OverlayPanel.make(frame: .zero)
        panel.ignoresMouseEvents = true
        panel.contentView = FixedHostingView.make(PawPrintsView())
        self.printsPanel = panel
        return panel
    }
}
