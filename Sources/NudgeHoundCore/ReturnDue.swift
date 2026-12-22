import Foundation

public enum ReturnDue: Equatable, Sendable {
    case present(Nudge)
    case wait(ReturnTicket)
    case gone
}
