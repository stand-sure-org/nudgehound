import NudgeHoundCore

struct DogPose: Equatable {
    let headTilt: Double
    let earLift: Double
    let eyeOpenness: Double
    let hops: Bool
    let symbol: String
    let prop: DogProp

    init(kind: NudgeKind, pose: NudgePose? = nil) {
        if let pose {
            self.init(pose: pose)
            return
        }
        self.init(kind: kind)
    }

    private init(kind: NudgeKind) {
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

    private init(pose: NudgePose) {
        switch pose {
        case .card:
            self.init(headTilt: -6, earLift: 0.5, eyeOpenness: 1, hops: false, symbol: "rectangle.stack.fill", prop: .cardInMouth)
        case .gate:
            self.init(headTilt: 10, earLift: 1, eyeOpenness: 0.4, hops: false, symbol: "exclamationmark.shield.fill", prop: .hackles)
        case .door:
            self.init(headTilt: -10, earLift: 0.4, eyeOpenness: 0.9, hops: false, symbol: "door.left.hand.closed", prop: .raisedPaw)
        }
    }

    private init(headTilt: Double, earLift: Double, eyeOpenness: Double, hops: Bool, symbol: String, prop: DogProp = .none) {
        self.headTilt = headTilt
        self.earLift = earLift
        self.eyeOpenness = eyeOpenness
        self.hops = hops
        self.symbol = symbol
        self.prop = prop
    }
}
