import Foundation

public struct LinkParser: Sendable {
    public static let maxLength = 2048
    private static let webSchemes: Set<String> = ["http", "https"]
    private static let localHosts: Set<String> = ["", "localhost"]

    public init() {}

    public func parse(_ raw: String?, into problems: inout [NudgeProblem]) -> NudgeLink? {
        let trimmed = raw?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !trimmed.isEmpty else {
            return nil
        }
        guard trimmed.count <= Self.maxLength else {
            problems.append(.linkTooLong(trimmed.count))
            return nil
        }
        guard let link = self.link(from: trimmed) else {
            problems.append(.unsupportedLink)
            return nil
        }
        return link
    }

    private func link(from text: String) -> NudgeLink? {
        if text.hasPrefix("/") {
            return self.fileLink(URL(fileURLWithPath: text))
        }
        guard let url = URL(string: text), let scheme = url.scheme?.lowercased() else {
            return nil
        }
        if Self.webSchemes.contains(scheme) {
            return self.webLink(url)
        }
        if scheme == "file", Self.localHosts.contains(url.host?.lowercased() ?? "") {
            return self.fileLink(url)
        }
        return nil
    }

    private func webLink(_ url: URL) -> NudgeLink? {
        guard let host = url.host, !host.isEmpty else {
            return nil
        }
        let label = url.port.map { "\(host):\($0)" } ?? host
        return NudgeLink(url: url, label: label)
    }

    private func fileLink(_ url: URL) -> NudgeLink? {
        guard url.path.hasPrefix("/"), !url.lastPathComponent.isEmpty, url.path != "/" else {
            return nil
        }
        return NudgeLink(url: url, label: url.lastPathComponent)
    }
}
