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

    static func start(overlay: OverlayController) throws -> AppRuntime {
        let store = ConfigStore(directory: AppPaths.supportDirectory())
        let config = try store.loadOrCreate()
        let folder = store.dropFolder(for: config)
        try folder.prepare()
        let snooze = Snooze()
        let service = self.makeService(config: config, snooze: snooze, overlay: overlay)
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
        runtime.listener.start()
        runtime.watcher.start()
        return runtime
    }

    private static func makeService(config: NudgeHoundConfig, snooze: Snooze, overlay: OverlayController) -> NudgeService {
        NudgeService(
            validator: NudgeValidator(),
            quiet: QuietSchedule(hours: config.quietHours, snooze: snooze),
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
