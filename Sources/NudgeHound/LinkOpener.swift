import AppKit
import NudgeHoundCore
import UniformTypeIdentifiers

@MainActor
enum LinkOpener {
    private static let runnableTypes: [UTType] = [.application, .applicationBundle, .executable, .script, .package]

    static func open(_ link: NudgeLink) {
        guard link.isFile else {
            NSWorkspace.shared.open(link.url)
            return
        }
        let target = link.url.resolvingSymlinksInPath()
        switch FileLinkPolicy.action(for: self.facts(named: link.url, resolved: target)) {
        case .open:
            NSWorkspace.shared.open(target)
        case .reveal:
            NSWorkspace.shared.activateFileViewerSelecting([target])
        }
    }

    private static func facts(named url: URL, resolved: URL) -> FileFacts {
        let keys: Set<URLResourceKey> = [.contentTypeKey, .isDirectoryKey, .isPackageKey]
        let values = try? resolved.resourceValues(forKeys: keys)
        return FileFacts(
            pathExtensions: [url.pathExtension, resolved.pathExtension],
            exists: values != nil,
            isDirectory: values?.isDirectory == true,
            isPackage: values?.isPackage == true,
            isExecutable: FileManager.default.isExecutableFile(atPath: resolved.path),
            typeMightRunCode: values?.contentType.map(self.mightRunCode)
        )
    }

    private static func mightRunCode(_ type: UTType) -> Bool {
        self.runnableTypes.contains { type.conforms(to: $0) }
    }
}
