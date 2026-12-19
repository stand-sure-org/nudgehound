import NudgeHoundCore

struct MainActorSink: NudgeSink {
    let overlay: OverlayController

    func present(_ nudge: Nudge) {
        Task { @MainActor in
            self.overlay.present(nudge)
        }
    }
}
