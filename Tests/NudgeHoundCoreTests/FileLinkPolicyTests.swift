import NudgeHoundCore
import XCTest

final class FileLinkPolicyTests: XCTestCase {
    func testPlainDocumentOpens() {
        XCTAssertEqual(self.action(["pdf"]), .open)
    }

    func testPlainFolderOpens() {
        XCTAssertEqual(self.action([""], isDirectory: true, isExecutable: true), .open)
    }

    func testMissingFileIsOnlyRevealed() {
        XCTAssertEqual(FileLinkPolicy.action(for: FileFacts(pathExtensions: ["pdf"], exists: false, typeMightRunCode: false)), .reveal)
    }

    func testUnknownTypeIsOnlyRevealed() {
        XCTAssertEqual(self.action(["pdf"], type: nil), .reveal)
    }

    func testRunnableTypeIsOnlyRevealed() {
        XCTAssertEqual(self.action(["txt"], type: true), .reveal)
    }

    func testPackageIsOnlyRevealed() {
        XCTAssertEqual(self.action([""], isDirectory: true, isPackage: true), .reveal)
    }

    func testExecutableFileIsOnlyRevealed() {
        XCTAssertEqual(self.action([""], isExecutable: true), .reveal)
    }

    func testRunnableExtensionsAreOnlyRevealed() {
        for ext in ["app", "APP", "command", "terminal", "webloc", "dmg", "jar", "scpt", "shortcut", "wflow", "pkg"] {
            XCTAssertEqual(self.action([ext]), .reveal, ext)
        }
    }

    func testSymlinkIsJudgedByEitherName() {
        XCTAssertEqual(self.action(["", "app"]), .reveal)
        XCTAssertEqual(self.action(["command", "txt"]), .reveal)
    }

    private func action(
        _ extensions: [String],
        isDirectory: Bool = false,
        isPackage: Bool = false,
        isExecutable: Bool = false,
        type: Bool? = false
    ) -> FileLinkAction {
        let facts = FileFacts(
            pathExtensions: extensions,
            exists: true,
            isDirectory: isDirectory,
            isPackage: isPackage,
            isExecutable: isExecutable,
            typeMightRunCode: type
        )
        return FileLinkPolicy.action(for: facts)
    }
}
