import NudgeHoundCore

@MainActor
final class DropFolderWatcher {
    private let scanner: DropFolderScanner
    private var task: Task<Void, Never>?

    init(scanner: DropFolderScanner) {
        self.scanner = scanner
    }

    func start() {
        let scanner = self.scanner
        self.task = Task {
            while !Task.isCancelled {
                _ = scanner.scan()
                try? await Task.sleep(for: .seconds(1))
            }
        }
    }
}
