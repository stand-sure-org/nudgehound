#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

public struct PawStep: Equatable, Sendable {
    public let x: CGFloat
    public let y: CGFloat
    public let left: Bool
}
