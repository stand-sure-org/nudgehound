import SwiftUI

struct AppIcon: View {
    static let side: CGFloat = 1024
    private static let field = Color(red: 0x0d / 255, green: 0x11 / 255, blue: 0x17 / 255)
    private static let teal = Color(red: 0x14 / 255, green: 0xb3 / 255, blue: 0xa1 / 255)

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 185, style: .continuous)
                .fill(Self.field)
                .overlay(RoundedRectangle(cornerRadius: 185, style: .continuous).stroke(Self.teal, lineWidth: 18))
                .frame(width: 824, height: 824)
            DogFigure(pose: DogPose(kind: .attention), wagging: true)
                .frame(width: 180, height: 130)
                .scaleEffect(3.6)
                .offset(x: -24, y: 24)
        }
        .frame(width: Self.side, height: Self.side)
    }
}
