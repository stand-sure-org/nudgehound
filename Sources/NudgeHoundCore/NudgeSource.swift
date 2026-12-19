import Foundation

public enum NudgeSource: Equatable, Sendable {
    case http
    case dropFile(String)
    case menu
}
