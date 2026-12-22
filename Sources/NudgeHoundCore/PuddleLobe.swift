#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

public struct PuddleLobe: Equatable, Sendable {
    public let width: CGFloat
    public let height: CGFloat
    public let x: CGFloat
    public let y: CGFloat

    public init(width: CGFloat, height: CGFloat, x: CGFloat, y: CGFloat) {
        self.width = width
        self.height = height
        self.x = x
        self.y = y
    }

    public var unitFrame: CGRect {
        CGRect(x: self.x - self.width / 2, y: self.y - self.height / 2, width: self.width, height: self.height)
    }
}
