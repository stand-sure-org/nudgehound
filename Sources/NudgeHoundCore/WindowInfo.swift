#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

public struct WindowInfo: Equatable, Sendable {
    public let ownerPID: Int32
    public let layer: Int
    public let bounds: CGRect

    public init(ownerPID: Int32, layer: Int, bounds: CGRect) {
        self.ownerPID = ownerPID
        self.layer = layer
        self.bounds = bounds
    }
}
