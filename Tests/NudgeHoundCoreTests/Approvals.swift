import Foundation
import XCTest

enum Approvals {
    static func verify(_ received: String, named name: String, file: StaticString = #filePath, line: UInt = #line) {
        let directory = URL(fileURLWithPath: "\(file)").deletingLastPathComponent().appendingPathComponent("Approved")
        let approvedURL = directory.appendingPathComponent("\(name).approved.txt")
        let receivedURL = directory.appendingPathComponent("\(name).received.txt")
        if (try? String(contentsOf: approvedURL, encoding: .utf8)) == received {
            try? FileManager.default.removeItem(at: receivedURL)
            return
        }
        try? received.write(to: receivedURL, atomically: true, encoding: .utf8)
        XCTFail("\(name) differs from its approved copy. Received:\n\(received)", file: file, line: line)
    }

    static func render(_ response: Data) -> String {
        String(decoding: response, as: UTF8.self).replacingOccurrences(of: "\r\n", with: "\\r\\n\n")
    }
}
