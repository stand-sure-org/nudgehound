import SwiftUI

struct DogHead: View {
    let pose: DogPose

    var body: some View {
        ZStack {
            self.ear.rotationEffect(.degrees(25 - 50 * self.pose.earLift), anchor: .top).offset(x: -27, y: -4)
            self.ear.rotationEffect(.degrees(-25 + 50 * self.pose.earLift), anchor: .top).offset(x: 27, y: -4)
            Circle().fill(DogFigure.coat).frame(width: 66, height: 66)
            Ellipse().fill(Color.white.opacity(0.85)).frame(width: 34, height: 24).offset(x: 6, y: 14)
            Circle().fill(Color.black).frame(width: 12, height: 11).offset(x: 8, y: 7)
            self.eye.offset(x: -10, y: -9)
            self.eye.offset(x: 16, y: -9)
            if self.pose.prop == .cardInMouth {
                CardInMouth().offset(x: 24, y: 26)
            }
        }
        .rotationEffect(.degrees(self.pose.headTilt))
    }

    private var ear: some View {
        Ellipse().fill(DogFigure.patch).frame(width: 22, height: 40)
    }

    private var eye: some View {
        Capsule().fill(Color.black).frame(width: 9, height: max(2, 12 * self.pose.eyeOpenness))
    }
}
