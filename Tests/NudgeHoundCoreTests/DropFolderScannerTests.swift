import Foundation
import NudgeHoundCore
import XCTest

final class DropFolderScannerTests: XCTestCase {
    private var temporary: TemporaryDirectory?
    private let sink = RecordingSink()

    override func setUpWithError() throws {
        self.temporary = try TemporaryDirectory()
    }

    override func tearDown() {
        self.temporary?.remove()
    }

    private func folder() throws -> DropFolder {
        let folder = DropFolder(inbox: try XCTUnwrap(self.temporary).url)
        try folder.prepare()
        return folder
    }

    private func drop(_ text: String, named name: String, in folder: DropFolder) throws {
        try Data(text.utf8).write(to: folder.inbox.appendingPathComponent(name))
    }

    func testValidDropIsShownAndMovedToDone() throws {
        let folder = try self.folder()
        try self.drop(#"{"kind":"break"}"#, named: "stretch.json", in: folder)

        let results = DropFolderScanner(folder: folder, service: TestServices.make(sink: self.sink)).scan()

        XCTAssertEqual(results.map(\.file), ["stretch.json"])
        XCTAssertEqual(self.sink.presented.map(\.source), [.dropFile("stretch.json")])
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.done.appendingPathComponent("stretch.json").path))
        XCTAssertEqual(try folder.pendingFiles(), [])
    }

    func testDropCarriesItsLink() throws {
        let folder = try self.folder()
        try self.drop(#"{"kind":"attention","link":"/Users/me/report.pdf"}"#, named: "report.json", in: folder)

        _ = DropFolderScanner(folder: folder, service: TestServices.make(sink: self.sink)).scan()

        XCTAssertEqual(self.sink.presented.map(\.link?.label), ["report.pdf"])
    }

    func testBadDropIsMovedToRejected() throws {
        let folder = try self.folder()
        try self.drop("not json", named: "oops.json", in: folder)

        let results = DropFolderScanner(folder: folder, service: TestServices.make(sink: self.sink)).scan()

        XCTAssertEqual(results, [DropResult(file: "oops.json", outcome: .rejected([.malformedJSON]))])
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.rejected.appendingPathComponent("oops.json").path))
    }

    func testIgnoresOtherFilesAndTakesNamesInOrder() throws {
        let folder = try self.folder()
        try self.drop(#"{"kind":"eat"}"#, named: "b.json", in: folder)
        try self.drop(#"{"kind":"attention"}"#, named: "a.json", in: folder)
        try self.drop(#"{"kind":"eat"}"#, named: "c.json.tmp", in: folder)
        try self.drop(#"{"kind":"eat"}"#, named: ".hidden.json", in: folder)

        _ = DropFolderScanner(folder: folder, service: TestServices.make(sink: self.sink)).scan()

        XCTAssertEqual(self.sink.presented.map(\.kind), [.attention, .eat])
    }

    func testDuplicateDropIsMovedToDone() throws {
        let folder = try self.folder()
        try self.drop(#"{"kind":"eat"}"#, named: "one.json", in: folder)
        try self.drop(#"{"kind":"eat"}"#, named: "two.json", in: folder)

        _ = DropFolderScanner(folder: folder, service: TestServices.make(sink: self.sink)).scan()

        XCTAssertEqual(self.sink.presented.count, 1)
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.done.appendingPathComponent("two.json").path))
    }

    func testRecallDropIsMovedToDone() throws {
        let folder = try self.folder()
        try self.drop(#"{"recall":"req-7f3"}"#, named: "recall.json", in: folder)

        _ = DropFolderScanner(folder: folder, service: TestServices.make(sink: self.sink)).scan()

        XCTAssertEqual(self.sink.recalled, ["req-7f3"])
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder.done.appendingPathComponent("recall.json").path))
    }
}
