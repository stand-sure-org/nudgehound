import SwiftUI

struct DogFigure: View {
    static let coat = Color(red: 0.80, green: 0.58, blue: 0.36)
    static let patch = Color(red: 0.52, green: 0.34, blue: 0.19)

    let pose: DogPose
    let wagging: Bool
    var marking = false
    var crossing = false

    var body: some View {
        ZStack {
            self.tail.offset(x: -64, y: -10)
            self.legs.offset(y: 40)
            if self.pose.prop == .hackles {
                Hackles(bristling: self.wagging).offset(x: -6, y: -22)
            }
            Capsule().fill(Self.coat).frame(width: 124, height: 62).offset(y: 12)
            DogHead(pose: self.pose).offset(x: 54, y: -26)
        }
        .offset(y: self.pose.hops && self.wagging ? -6 : 0)
    }

    private var tail: some View {
        Capsule()
            .fill(Self.patch)
            .frame(width: 12, height: 44)
            .rotationEffect(.degrees(self.wagging ? 40 : -12), anchor: .bottom)
    }

    private var legs: some View {
        HStack(spacing: 16) {
            ForEach(0..<4, id: \.self) { index in
                if index == 0 && self.marking {
                    self.markingLeg
                } else if self.crossing && index >= 2 {
                    self.crossedLeg(index == 2 ? -30 : 30)
                } else {
                    self.leg(raised: index == 3 && self.pose.prop == .raisedPaw)
                }
            }
        }
    }

    private var markingLeg: some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(Self.coat)
            .frame(width: 14, height: 30)
            .rotationEffect(.degrees(55), anchor: .top)
    }

    private func crossedLeg(_ degrees: Double) -> some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(Self.coat)
            .frame(width: 14, height: 30)
            .rotationEffect(.degrees(degrees), anchor: .top)
    }

    private func leg(raised: Bool) -> some View {
        RoundedRectangle(cornerRadius: 5)
            .fill(Self.coat)
            .frame(width: 14, height: 30)
            .rotationEffect(.degrees(raised ? (self.wagging ? -70 : -35) : 0), anchor: .top)
    }
}
