import Foundation

public enum HopSpots {
    public static func offsets(span: Double, width: Double, count: Int) -> [Double] {
        guard count > 1, span > width else {
            return [0]
        }
        let step = (span - width) / Double(count - 1)
        return (0..<count).map { Double($0) * step }
    }

    public static func route<Spot>(through spots: [Spot]) -> [Spot] {
        guard spots.count > 2 else {
            return spots
        }
        return spots + spots.dropFirst().dropLast().reversed()
    }
}
