import SwiftUI

struct PawPrint: View {
    var body: some View {
        ZStack {
            Ellipse().frame(width: 20, height: 17).offset(y: 6)
            ForEach(Array(Self.toes.enumerated()), id: \.offset) { _, toe in
                Ellipse().frame(width: 8, height: 10).offset(x: toe.x, y: toe.y)
            }
        }
        .foregroundStyle(DogFigure.patch.opacity(0.55))
        .frame(width: 30, height: 30)
    }

    private static let toes: [CGPoint] = [
        CGPoint(x: -10, y: -5), CGPoint(x: -4, y: -10), CGPoint(x: 4, y: -10), CGPoint(x: 10, y: -5),
    ]
}
