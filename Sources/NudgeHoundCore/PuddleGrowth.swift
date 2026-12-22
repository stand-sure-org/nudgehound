#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

public enum PuddleGrowth {
    public static let cap: CGFloat = 0.35
    public static let aspect: CGFloat = 2.4
    public static let maxHeightShare: CGFloat = 0.8
    public static let lobes = [
        PuddleLobe(width: 1, height: 1, x: 0, y: 0),
        PuddleLobe(width: 0.45, height: 0.7, x: -0.275, y: -0.12),
        PuddleLobe(width: 0.35, height: 0.55, x: 0.325, y: 0.1),
    ]

    public static func size(in window: CGSize, progress: Double) -> CGSize {
        let share = CGFloat(min(max(progress, 0), 1))
        let target = self.cap * window.width * window.height * share
        guard target > 0 else {
            return .zero
        }
        let width = min((4 * target * self.aspect / .pi).squareRoot(), window.width)
        let height = min(4 * target / (.pi * width), window.height * self.maxHeightShare)
        return CGSize(width: width, height: height)
    }

    public static func area(of size: CGSize) -> CGFloat {
        .pi / 4 * size.width * size.height
    }
}
