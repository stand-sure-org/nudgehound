#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

public enum FrontWindowPicker {
    public static func pick(_ windows: [WindowInfo], frontmostPID: Int32?, ownPID: Int32, minimum: CGSize) -> CGRect? {
        guard let frontmostPID, frontmostPID != ownPID else {
            return nil
        }
        return windows.first { window in
            window.ownerPID == frontmostPID && window.layer == 0 && self.fits(window.bounds, minimum)
        }?.bounds
    }

    private static func fits(_ bounds: CGRect, _ minimum: CGSize) -> Bool {
        bounds.width >= minimum.width && bounds.height >= minimum.height
    }
}
