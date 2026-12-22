import Foundation
import NudgeHoundCore
import XCTest

final class ConfigStoreTests: XCTestCase {
    private var temporary: TemporaryDirectory?

    override func setUpWithError() throws {
        self.temporary = try TemporaryDirectory()
    }

    override func tearDown() {
        self.temporary?.remove()
    }

    private func store() throws -> ConfigStore {
        ConfigStore(directory: try XCTUnwrap(self.temporary).url.appendingPathComponent("NudgeHound"))
    }

    func testFirstRunWritesAPrivateConfigWithAToken() throws {
        let store = try self.store()

        let config = try store.loadOrCreate()

        XCTAssertEqual(config.port, NudgeHoundConfig.defaultPort)
        XCTAssertEqual(config.token.count, 64)
        XCTAssertEqual(try self.permissions(of: store.file), 0o600)
    }

    func testLaterRunsReadTheSameConfig() throws {
        let store = try self.store()
        let first = try store.loadOrCreate()

        XCTAssertEqual(try store.loadOrCreate(), first)
    }

    func testOutOfRangePortIsRefused() throws {
        let store = try self.store()
        try store.save(NudgeHoundConfig(port: 80, token: TestRequests.token))

        XCTAssertThrowsError(try store.load()) { error in
            XCTAssertEqual(error as? ConfigProblem, .portOutOfRange(80))
        }
    }

    func testEscalationDelaysDefaultAndCanBeSetInMinutes() {
        XCTAssertEqual(NudgeHoundConfig(token: TestRequests.token).escalationDelays, EscalationLadder.defaultDelays)
        let tuned = NudgeHoundConfig(token: TestRequests.token, escalationMinutes: [1, 2.5])

        XCTAssertEqual(tuned.escalationDelays, [60, 150])
    }

    func testNonPositiveEscalationMinutesAreRefused() throws {
        let store = try self.store()
        try store.save(NudgeHoundConfig(token: TestRequests.token, escalationMinutes: [2, 0]))

        XCTAssertThrowsError(try store.load()) { error in
            XCTAssertEqual(error as? ConfigProblem, .escalationMinutesNotPositive)
        }
    }

    func testDropFolderDefaultsBesideTheConfig() throws {
        let store = try self.store()
        let folder = store.dropFolder(for: NudgeHoundConfig(token: TestRequests.token))

        XCTAssertEqual(folder.inbox.lastPathComponent, "drop")
        XCTAssertEqual(folder.inbox.deletingLastPathComponent().standardizedFileURL.path, store.directory.standardizedFileURL.path)
    }

    private func permissions(of file: URL) throws -> Int? {
        let value = try FileManager.default.attributesOfItem(atPath: file.path)[.posixPermissions]
        return (value as? Int) ?? (value as? NSNumber)?.intValue
    }
}
