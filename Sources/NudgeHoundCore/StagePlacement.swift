#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation

public enum StagePlacement {
    public static let inset: CGFloat = 16
    public static let titleBarDrop: CGFloat = 30

    public static func dogFrame(stage: EscalationStage?, window: CGRect?, dogSize: CGSize, visible: CGRect) -> CGRect? {
        guard let stage, let window, let origin = self.origin(stage, window: window, dogSize: dogSize) else {
            return nil
        }
        return self.clamp(CGRect(origin: origin, size: dogSize), into: visible)
    }

    private static func origin(_ stage: EscalationStage, window: CGRect, dogSize: CGSize) -> CGPoint? {
        let x = window.maxX - self.inset - dogSize.width
        switch stage {
        case .returns: return nil
        case .pawPrints: return CGPoint(x: x, y: window.minY + self.inset)
        case .sitsOnWindow, .marks: return CGPoint(x: x, y: window.maxY - self.titleBarDrop)
        }
    }

    private static func clamp(_ frame: CGRect, into visible: CGRect) -> CGRect {
        let x = min(max(frame.minX, visible.minX), visible.maxX - frame.width)
        let y = min(max(frame.minY, visible.minY), visible.maxY - frame.height)
        return CGRect(x: x, y: y, width: frame.width, height: frame.height)
    }
}
