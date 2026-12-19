import Foundation

enum CurlExample {
    static func text(port: Int, token: String) -> String {
        [
            "curl -s -X POST http://127.0.0.1:\(port)/nudge",
            "-H 'Authorization: Bearer \(token)'",
            "-H 'Content-Type: application/json'",
            #"-d '{"kind":"eat","message":"Lunch?"}'"#,
        ].joined(separator: " ")
    }
}
