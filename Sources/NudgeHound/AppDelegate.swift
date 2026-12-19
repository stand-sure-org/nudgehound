import AppKit
import NudgeHoundCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let overlay = OverlayController()
    private var runtime: AppRuntime?
    private var statusItem: NSStatusItem?

    func applicationDidFinishLaunching(_ notification: Notification) {
        do {
            let runtime = try AppRuntime.start(overlay: self.overlay)
            self.runtime = runtime
            self.statusItem = StatusMenu.install(runtime: runtime)
        } catch {
            self.failToStart(error)
        }
    }

    private func failToStart(_ error: Error) {
        let alert = NSAlert()
        alert.messageText = "NudgeHound couldn't start"
        alert.informativeText = String(describing: error)
        alert.runModal()
        NSApplication.shared.terminate(nil)
    }
}
