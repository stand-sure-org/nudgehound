import Foundation

public struct NudgeHTTPHandler: Sendable {
    private let service: NudgeService
    private let gate: TokenGate
    private let allowedHosts: Set<String>

    public init(service: NudgeService, gate: TokenGate, port: Int) {
        self.service = service
        self.gate = gate
        self.allowedHosts = ["127.0.0.1:\(port)", "localhost:\(port)"]
    }

    public func handle(_ request: HTTPRequest) -> HTTPResponse {
        if let refusal = self.refusal(for: request) {
            return refusal
        }
        switch (request.method, request.path) {
        case ("GET", "/health"):
            return HTTPReplies.healthy
        case ("POST", "/nudge"):
            return self.nudge(request)
        case (_, "/health"), (_, "/nudge"):
            return HTTPReplies.methodNotAllowed
        default:
            return HTTPReplies.notFound
        }
    }

    private func refusal(for request: HTTPRequest) -> HTTPResponse? {
        guard let host = request.header("host"), self.allowedHosts.contains(host.lowercased()) else {
            return HTTPReplies.forbidden
        }
        guard request.header("origin") == nil else {
            return HTTPReplies.forbidden
        }
        return nil
    }

    private func nudge(_ request: HTTPRequest) -> HTTPResponse {
        guard self.gate.allows(authorization: request.header("authorization")) else {
            return HTTPReplies.unauthorized
        }
        guard self.isJSON(request) else {
            return HTTPReplies.unsupportedMediaType
        }
        guard let body = try? JSONDecoder().decode(NudgeRequest.self, from: request.body) else {
            return HTTPReplies.rejected([.malformedJSON])
        }
        return HTTPReplies.reply(to: self.service.submit(body, source: .http))
    }

    private func isJSON(_ request: HTTPRequest) -> Bool {
        request.header("content-type")?.lowercased().hasPrefix("application/json") ?? false
    }
}
