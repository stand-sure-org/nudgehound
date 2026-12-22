import AppKit
import NudgeHoundCore

@MainActor
final class AppRuntime {
    private let config: NudgeHoundConfig
    private let service: NudgeService
    private let folder: DropFolder
    private let snooze: Snooze
    private let listener: LoopbackListener
    private let watcher: DropFolderWatcher
    private let overlay: OverlayController

    private init(
        config: NudgeHoundConfig,
        service: NudgeService,
        folder: DropFolder,
        snooze: Snooze,
        listener: LoopbackListener,
        overlay: OverlayController
    ) {
        self.overlay = overlay
        self.config = config
        self.service = service
        self.folder = folder
        self.snooze = snooze
        self.listener = listener
        self.watcher = DropFolderWatcher(scanner: DropFolderScanner(folder: folder, service: service))
    }

    static func start() throws -> AppRuntime {
        let store = ConfigStore(directory: AppPaths.supportDirectory())
        let config = try store.loadOrCreate()
        let folder = store.dropFolder(for: config)
        try folder.prepare()
        let snooze = Snooze()
        let quiet = QuietSchedule(hours: config.quietHours, snooze: snooze)
        let overlay = self.makeOverlay(config: config, quiet: quiet)
        let service = self.makeService(quiet: quiet, overlay: overlay)
        let handler = NudgeHTTPHandler(service: service, gate: TokenGate(token: config.token), port: config.port)
        let listener = try LoopbackListener(port: config.port, handler: handler)
        let runtime = AppRuntime(
            config: config,
            service: service,
            folder: folder,
            snooze: snooze,
            listener: listener,
            overlay: overlay
        )
        runtime.overlay.polite = runtime.polite
        runtime.listener.start()
        runtime.watcher.start()
        return runtime
    }

    private static func makeOverlay(config: NudgeHoundConfig, quiet: QuietSchedule) -> OverlayController {
        let ladder = EscalationLadder(delays: config.escalationDelays, lastStage: .marks)
        return OverlayController(escalations: Escalations(ladder: ladder), quiet: quiet)
    }

    private static func makeService(quiet: QuietSchedule, overlay: OverlayController) -> NudgeService {
        NudgeService(
            validator: NudgeValidator(),
            quiet: quiet,
            repeats: RecentNudges(),
            clock: SystemClock(),
            sink: MainActorSink(overlay: overlay)
        )
    }

    func tryNudge(_ kind: NudgeKind) {
        _ = self.service.submit(NudgeRequest(kind: kind.rawValue, urgency: Urgency.high.rawValue), source: .menu)
    }

    func tryPose(_ pose: NudgePose) {
        let request = NudgeRequest(kind: NudgeKind.attention.rawValue, urgency: Urgency.high.rawValue, pose: pose.rawValue)
        _ = self.service.submit(request, source: .menu)
    }

    func tryKnock() {
        let request = NudgeRequest(kind: NudgeKind.attention.rawValue, message: "Knock knock! Click me when you're here.", urgency: Urgency.critical.rawValue)
        _ = self.service.submit(request, source: .menu)
    }

    static let politeKey = "politeMode"

    var polite: Bool {
        UserDefaults.standard.bool(forKey: Self.politeKey)
    }

    func togglePolite() -> Bool {
        let polite = !self.polite
        UserDefaults.standard.set(polite, forKey: Self.politeKey)
        self.overlay.polite = polite
        return polite
    }

    func dismissDog() {
        self.overlay.dismissCurrent()
    }

    func snoozeForAnHour() {
        self.snooze.snooze(until: Date().addingTimeInterval(60 * 60))
    }

    func resume() {
        self.snooze.clear()
    }

    func copyCurlExample() {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(CurlExample.text(port: self.config.port, token: self.config.token), forType: .string)
    }

    func openDropFolder() {
        NSWorkspace.shared.open(self.folder.inbox)
    }
}
