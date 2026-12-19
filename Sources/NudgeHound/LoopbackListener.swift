import Foundation
import Network
import NudgeHoundCore

final class LoopbackListener: @unchecked Sendable {
    private let listener: NWListener
    private let handler: NudgeHTTPHandler
    private let queue = DispatchQueue(label: "io.standsure.nudgehound.listener")

    init(port: Int, handler: NudgeHTTPHandler) throws {
        guard let endpointPort = NWEndpoint.Port(rawValue: UInt16(clamping: port)) else {
            throw ListenerError.badPort(port)
        }
        let parameters = NWParameters.tcp
        parameters.requiredLocalEndpoint = .hostPort(host: .ipv4(.loopback), port: endpointPort)
        parameters.allowLocalEndpointReuse = true
        self.listener = try NWListener(using: parameters)
        self.handler = handler
    }

    func start() {
        let handler = self.handler
        let queue = self.queue
        self.listener.newConnectionHandler = { connection in
            ConnectionSession(connection: connection, handler: handler).begin(on: queue)
        }
        self.listener.start(queue: queue)
    }
}
