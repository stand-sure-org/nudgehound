#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

public enum PawTrail {
    public static let stagger: CGFloat = 14

    /// Steps in top-left view coordinates, walking left to right along the lower part of the area.
    public static func steps(across size: CGSize, stopBefore reserved: CGFloat, spacing: CGFloat) -> [PawStep] {
        let end = size.width - reserved
        guard spacing > 0, end >= spacing else {
            return []
        }
        let baseline = size.height * 0.7
        return stride(from: spacing, through: end, by: spacing).enumerated().map { index, x in
            let left = index.isMultiple(of: 2)
            return PawStep(x: x, y: baseline + (left ? -self.stagger : self.stagger), left: left)
        }
    }
}
