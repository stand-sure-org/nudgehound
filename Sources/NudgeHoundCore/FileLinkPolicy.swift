import Foundation

public enum FileLinkPolicy {
    public static let revealOnlyExtensions: Set<String> = [
        "action", "app", "applescript", "bundle", "command", "dmg", "fileloc", "inetloc", "jar", "kext",
        "mobileconfig", "mpkg", "pkg", "plugin", "prefpane", "scpt", "scptd", "sh", "shortcut", "terminal",
        "tool", "webloc", "wflow", "workflow",
    ]

    public static func action(for facts: FileFacts) -> FileLinkAction {
        guard facts.exists, !self.hasRevealOnlyExtension(facts) else {
            return .reveal
        }
        if facts.isPackage || (facts.isExecutable && !facts.isDirectory) {
            return .reveal
        }
        return facts.typeMightRunCode == false ? .open : .reveal
    }

    private static func hasRevealOnlyExtension(_ facts: FileFacts) -> Bool {
        facts.pathExtensions.contains { self.revealOnlyExtensions.contains($0.lowercased()) }
    }
}
