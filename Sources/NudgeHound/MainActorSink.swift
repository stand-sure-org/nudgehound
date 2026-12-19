import NudgeHoundCore

struct MainActorSink: NudgeSink {
    let overlay: OverlayController

    func present(_ nudge: Nudge) {
        Task { @MainActor in
            self.overlay.present(nudge)
        }
    }

    func recall(id: String) {
        Task { @MainActor in
            self.overlay.recall(id: id)
        }
    }
}
