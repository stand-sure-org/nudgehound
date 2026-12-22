#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

public enum ScreenGeometry {
    public static func appKitRect(fromCG rect: CGRect, primaryHeight: CGFloat) -> CGRect {
        CGRect(x: rect.minX, y: primaryHeight - rect.maxY, width: rect.width, height: rect.height)
    }
}
