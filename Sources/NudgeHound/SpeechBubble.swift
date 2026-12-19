import SwiftUI

struct SpeechBubble: View {
    let text: String
    let symbol: String
    let caller: String?

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: self.symbol).font(.title3)
            VStack(alignment: .leading, spacing: 4) {
                Text(self.text)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .fixedSize(horizontal: false, vertical: true)
                self.callerLine
            }
        }
        .foregroundStyle(Color.black)
        .padding(12)
        .frame(maxWidth: 300, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white).shadow(radius: 4))
    }

    @ViewBuilder
    private var callerLine: some View {
        if let caller = self.caller {
            Text("from \(caller)")
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundStyle(Color.gray)
        }
    }
}
