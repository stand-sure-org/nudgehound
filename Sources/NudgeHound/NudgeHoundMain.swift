import AppKit

@main
enum NudgeHoundMain {
    @MainActor
    static func main() {
        if let path = IconRenderer.requestedPath(in: CommandLine.arguments) {
            guard IconRenderer.render(to: path) else {
                FileHandle.standardError.write(Data("NudgeHound: could not render the icon to \(path)\n".utf8))
                exit(1)
            }
            exit(0)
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
