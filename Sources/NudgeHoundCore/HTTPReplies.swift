import Foundation

enum HTTPReplies {
    static let healthy = HTTPResponse.json(200, "OK", ResponseBody(status: "ok"))
    static let badRequest = HTTPResponse.json(400, "Bad Request", ResponseBody(status: "bad-request"))
    static let unauthorized = HTTPResponse.json(401, "Unauthorized", ResponseBody(status: "unauthorized"))
    static let forbidden = HTTPResponse.json(403, "Forbidden", ResponseBody(status: "forbidden"))
    static let notFound = HTTPResponse.json(404, "Not Found", ResponseBody(status: "not-found"))
    static let methodNotAllowed = HTTPResponse.json(405, "Method Not Allowed", ResponseBody(status: "method-not-allowed"))
    static let lengthRequired = HTTPResponse.json(411, "Length Required", ResponseBody(status: "length-required"))
    static let tooLarge = HTTPResponse.json(413, "Content Too Large", ResponseBody(status: "too-large"))
    static let unsupportedMediaType = HTTPResponse.json(
        415,
        "Unsupported Media Type",
        ResponseBody(status: "unsupported-media-type")
    )

    static func rejected(_ problems: [NudgeProblem]) -> HTTPResponse {
        HTTPResponse.json(422, "Unprocessable Content", ResponseBody(status: "rejected", problems: problems.map(\.description)))
    }

    static func reply(to outcome: NudgeOutcome) -> HTTPResponse {
        switch outcome {
        case .shown:
            HTTPResponse.json(202, "Accepted", ResponseBody(status: "shown"))
        case .quiet:
            HTTPResponse.json(202, "Accepted", ResponseBody(status: "quiet"))
        case .duplicate:
            HTTPResponse.json(202, "Accepted", ResponseBody(status: "duplicate"))
        case .recalled:
            HTTPResponse.json(202, "Accepted", ResponseBody(status: "recalled"))
        case let .rejected(problems):
            self.rejected(problems)
        }
    }
}
