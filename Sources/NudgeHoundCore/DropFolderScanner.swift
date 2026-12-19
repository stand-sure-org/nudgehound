import Foundation

public struct DropFolderScanner: Sendable {
    public static let maxBytes = 64 * 1024
    private let folder: DropFolder
    private let service: NudgeService

    public init(folder: DropFolder, service: NudgeService) {
        self.folder = folder
        self.service = service
    }

    public func scan() -> [DropResult] {
        let files = (try? self.folder.pendingFiles()) ?? []
        return files.map { self.process($0) }
    }

    private func process(_ file: URL) -> DropResult {
        let name = file.lastPathComponent
        let outcome = self.outcome(for: file, name: name)
        self.move(file, into: self.destination(for: outcome))
        return DropResult(file: name, outcome: outcome)
    }

    private func outcome(for file: URL, name: String) -> NudgeOutcome {
        guard let request = self.read(file) else {
            return .rejected([.malformedJSON])
        }
        return self.service.submit(request, source: .dropFile(name))
    }

    private func read(_ file: URL) -> NudgeRequest? {
        guard let data = try? Data(contentsOf: file), data.count <= Self.maxBytes else {
            return nil
        }
        return try? JSONDecoder().decode(NudgeRequest.self, from: data)
    }

    private func destination(for outcome: NudgeOutcome) -> URL {
        if case .rejected = outcome {
            return self.folder.rejected
        }
        return self.folder.done
    }

    private func move(_ file: URL, into directory: URL) {
        let target = directory.appendingPathComponent(file.lastPathComponent)
        try? FileManager.default.removeItem(at: target)
        do {
            try FileManager.default.moveItem(at: file, to: target)
        } catch {
            try? FileManager.default.removeItem(at: file)
        }
    }
}
