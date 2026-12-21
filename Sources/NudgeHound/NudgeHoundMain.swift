import AppKit

@main
enum NudgeHoundMain {
    @MainActor
    static func main() {
        if let path = IconRenderer.requestedPath(in: CommandLine.arguments) {
            exit(IconRenderer.render(to: path) ? 0 : 1)
        }
        let application = NSApplication.shared
        let delegate = AppDelegate()
        application.delegate = delegate
        application.setActivationPolicy(.accessory)
        withExtendedLifetime(delegate) {
            application.run()
        }
    }
}
