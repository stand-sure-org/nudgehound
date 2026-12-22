import Foundation

public enum DismissReason: Sendable, Equatable {
    case clicked
    case timedOut
    case recalled
    case menu
}
