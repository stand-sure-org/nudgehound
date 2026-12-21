import Foundation
import NudgeHoundCore
import XCTest

final class LinkParserTests: XCTestCase {
    private let parser = LinkParser()

    func testBlankLinkIsNoLink() {
        XCTAssertNil(self.parse(nil).link)
        XCTAssertNil(self.parse("   ").link)
        XCTAssertEqual(self.parse("  ").problems, [])
    }

    func testWebLinkIsLabelledByHost() {
        let link = self.parse(" https://example.com/a/b?q=1 ").link

        XCTAssertEqual(link?.url.absoluteString, "https://example.com/a/b?q=1")
        XCTAssertEqual(link?.label, "example.com")
        XCTAssertEqual(link?.isFile, false)
    }

    func testLabelKeepsPortButNeverTheFragment() {
        let link = self.parse("http://127.0.0.1:47824/#ask=a1&token=secret").link

        XCTAssertEqual(link?.label, "127.0.0.1:47824")
        XCTAssertEqual(link?.url.fragment, "ask=a1&token=secret")
    }

    func testSchemeIgnoresCase() {
        XCTAssertEqual(self.parse("HTTPS://example.com").link?.label, "example.com")
    }

    func testFileURLIsLabelledByName() {
        let link = self.parse("file:///Users/me/Reports/week%2051.pdf").link

        XCTAssertEqual(link?.url.path, "/Users/me/Reports/week 51.pdf")
        XCTAssertEqual(link?.label, "week 51.pdf")
        XCTAssertEqual(link?.isFile, true)
    }

    func testAbsolutePathBecomesFileURL() {
        let link = self.parse("/Users/me/Reports/week 51.pdf").link

        XCTAssertEqual(link?.url, URL(fileURLWithPath: "/Users/me/Reports/week 51.pdf"))
        XCTAssertEqual(link?.label, "week 51.pdf")
    }

    func testOtherSchemesAreRejected() {
        for raw in ["javascript:alert(1)", "ssh://host", "x-apple.systempreferences:", "ftp://example.com", "mailto:a@b.c"] {
            XCTAssertEqual(self.parse(raw).problems, [.unsupportedLink], raw)
        }
    }

    func testWebLinkNeedsHost() {
        XCTAssertEqual(self.parse("https:///path").problems, [.unsupportedLink])
    }

    func testRemoteFileHostIsRejected() {
        XCTAssertEqual(self.parse("file://server/share/x.txt").problems, [.unsupportedLink])
        XCTAssertNotNil(self.parse("file://localhost/tmp/x.txt").link)
    }

    func testRelativeTextIsRejected() {
        XCTAssertEqual(self.parse("notes.txt").problems, [.unsupportedLink])
        XCTAssertEqual(self.parse("~/notes.txt").problems, [.unsupportedLink])
    }

    func testLongLinkIsRejected() {
        let raw = "https://example.com/" + String(repeating: "a", count: LinkParser.maxLength)

        XCTAssertEqual(self.parse(raw).problems, [.linkTooLong(raw.count)])
    }

    private func parse(_ raw: String?) -> (link: NudgeLink?, problems: [NudgeProblem]) {
        var problems: [NudgeProblem] = []
        let link = self.parser.parse(raw, into: &problems)
        return (link, problems)
    }
}
