import AppKit
import NudgeHoundCore
import SwiftUI

@MainActor
final class StageScene {
    private let stage: EscalationStage?
    private let dogPanel: NSPanel
    private var coverPanel: NSPanel?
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
        self.placeCover(window)
    }

    func close() {
        guard let panel = self.coverPanel else {
            return
        }
        self.coverPanel = nil
        NSAnimationContext.runAnimationGroup { context in
            context.duration = 0.5
            panel.animator().alphaValue = 0
        }
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(550))
            panel.orderOut(nil)
        }
    }

    private func dogFrame(_ window: NSRect?) -> NSRect {
        let visible = window.flatMap(self.visibleFrame) ?? .zero
        let staged = StagePlacement.dogFrame(stage: self.stage, window: window, dogSize: OverlayPlacement.size(for: self.stage), visible: visible)
        return staged ?? OverlayPlacement.frame()
    }

    private func visibleFrame(containing window: NSRect) -> NSRect? {
        NSScreen.screens.first { $0.frame.intersects(window) }?.visibleFrame
    }

    private func placeCover(_ window: NSRect?) {
        guard let window, let content = self.cover(size: window.size) else {
            self.close()
            return
        }
        if self.coverPanel?.frame.size != window.size {
            self.coverPanel?.orderOut(nil)
            self.coverPanel = self.makeCoverPanel(content)
        }
        self.coverPanel?.setFrame(window, display: true)
        self.coverPanel?.orderFrontRegardless()
        self.dogPanel.orderFrontRegardless()
    }

    private func cover(size: CGSize) -> AnyView? {
        let reserved = OverlayPlacement.size.width
        switch self.stage {
        case .pawPrints: return AnyView(PawPrintsView(size: size, reserved: reserved))
        case .marks: return AnyView(PuddleView(size: size, dogWidth: reserved))
        default: return nil
        }
    }

    private func makeCoverPanel(_ content: AnyView) -> NSPanel {
        let panel = OverlayPanel.make(frame: .zero)
        panel.ignoresMouseEvents = true
        panel.contentView = FixedHostingView.make(content)
        return panel
    }
}
