import Foundation
import Network
import NudgeHoundCore

struct ConnectionSession: @unchecked Sendable {
    private static let timeout: DispatchTimeInterval = .seconds(5)
    private static let chunk = 16 * 1024

    let connection: NWConnection
    let handler: NudgeHTTPHandler

    func begin(on queue: DispatchQueue) {
        self.connection.start(queue: queue)
        queue.asyncAfter(deadline: .now() + Self.timeout) { [connection] in connection.cancel() }
        self.receive(Data())
    }

    private func receive(_ buffer: Data) {
        self.connection.receive(minimumIncompleteLength: 1, maximumLength: Self.chunk) { content, _, isComplete, error in
            var next = buffer
            if let content {
                next.append(content)
            }
            self.route(HTTPRequestParser().parse(next), buffer: next, canWait: !isComplete && error == nil)
        }
    }

    private func route(_ result: HTTPParseResult, buffer: Data, canWait: Bool) {
        switch result {
        case let .complete(request):
            self.send(self.handler.handle(request))
        case let .invalid(response):
            self.send(response)
        case .incomplete where canWait:
            self.receive(buffer)
        case .incomplete:
            self.connection.cancel()
        }
    }

    private func send(_ response: HTTPResponse) {
        self.connection.send(content: response.serialized(), completion: .contentProcessed { [connection] _ in
            connection.cancel()
        })
    }
}
