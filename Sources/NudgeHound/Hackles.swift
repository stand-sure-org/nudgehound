import SwiftUI

struct Hackles: View {
    let bristling: Bool

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<6, id: \.self) { _ in
                Triangle().fill(DogFigure.patch).frame(width: 12, height: self.bristling ? 14 : 10)
            }
        }
    }
}
