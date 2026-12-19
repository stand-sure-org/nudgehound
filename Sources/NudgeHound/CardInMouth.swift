import SwiftUI

struct CardInMouth: View {
    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: 3).fill(Color.white)
            RoundedRectangle(cornerRadius: 3).stroke(Color.gray, lineWidth: 1)
            VStack(alignment: .leading, spacing: 3) {
                Capsule().fill(Color.blue.opacity(0.7)).frame(width: 18, height: 3)
                Capsule().fill(Color.gray.opacity(0.6)).frame(width: 24, height: 2)
                Capsule().fill(Color.gray.opacity(0.6)).frame(width: 14, height: 2)
            }
            .padding(4)
        }
        .frame(width: 34, height: 24)
        .rotationEffect(.degrees(-12))
    }
}
