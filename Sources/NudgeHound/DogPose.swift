import NudgeHoundCore

struct DogPose: Equatable {
    let headTilt: Double
    let earLift: Double
    let eyeOpenness: Double
    let hops: Bool
    let symbol: String

    init(kind: NudgeKind) {
        switch kind {
        case .eat:
            self.init(headTilt: 0, earLift: 0.2, eyeOpenness: 1, hops: true, symbol: "fork.knife")
        case .takeBreak:
            self.init(headTilt: 8, earLift: 0, eyeOpenness: 0.55, hops: false, symbol: "figure.walk")
        case .suspicious:
            self.init(headTilt: -18, earLift: 0.6, eyeOpenness: 0.35, hops: false, symbol: "magnifyingglass")
        case .attention:
            self.init(headTilt: 0, earLift: 0.9, eyeOpenness: 1, hops: true, symbol: "exclamationmark.bubble.fill")
        }
    }

    private init(headTilt: Double, earLift: Double, eyeOpenness: Double, hops: Bool, symbol: String) {
        self.headTilt = headTilt
        self.earLift = earLift
        self.eyeOpenness = eyeOpenness
        self.hops = hops
        self.symbol = symbol
    }
}
