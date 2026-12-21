import AppKit
import NudgeHoundCore
import UniformTypeIdentifiers

@MainActor
enum LinkOpener {
    private static let runnableTypes: [UTType] = [.application, .applicationBundle, .executable, .script, .package]
    private static let runnableExtensions: Set<String> = [
        "action", "command", "fileloc", "inetloc", "mobileconfig", "mpkg", "pkg", "prefpane",
        "terminal", "tool", "webloc", "workflow",
    ]

    static func open(_ link: NudgeLink) {
        guard link.isFile else {
            NSWorkspace.shared.open(link.url)
            return
        }
        if self.mightRunCode(link.url) {
            NSWorkspace.shared.activateFileViewerSelecting([link.url])
        } else {
            NSWorkspace.shared.open(link.url)
        }
    }

    private static func mightRunCode(_ url: URL) -> Bool {
        if self.runnableExtensions.contains(url.pathExtension.lowercased()) {
            return true
        }
        let values = try? url.resourceValues(forKeys: [.contentTypeKey, .isDirectoryKey, .isPackageKey])
        if values?.isDirectory == true {
            return values?.isPackage == true
        }
        if FileManager.default.isExecutableFile(atPath: url.path) {
            return true
        }
        guard let type = values?.contentType else {
            return false
        }
        return self.runnableTypes.contains { type.conforms(to: $0) }
    }
}
