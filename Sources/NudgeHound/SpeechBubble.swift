import SwiftUI

struct SpeechBubble: View {
    let text: String
    let nag: String?
    let symbol: String
    let caller: String?
    let linkLabel: String?

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: self.symbol).font(.title3)
            VStack(alignment: .leading, spacing: 4) {
                self.nagLine
                Text(self.text)
                    .font(.system(size: 15, weight: .medium, design: .rounded))
                    .fixedSize(horizontal: false, vertical: true)
                self.callerLine
                self.linkLine
            }
        }
        .foregroundStyle(Color.black)
        .padding(12)
        .frame(maxWidth: 300, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 16).fill(Color.white).shadow(radius: 4))
    }

    @ViewBuilder
    private var nagLine: some View {
        if let nag = self.nag {
            Text(nag)
                .font(.system(size: 13, weight: .bold, design: .rounded))
                .foregroundStyle(Color.orange)
        }
    }

    @ViewBuilder
    private var callerLine: some View {
        if let caller = self.caller {
            Text("from \(caller)")
                .font(.system(size: 11, weight: .regular, design: .rounded))
                .foregroundStyle(Color.gray)
        }
    }

    @ViewBuilder
    private var linkLine: some View {
        if let label = self.linkLabel {
            Label("click to open \(label)", systemImage: "arrow.up.right.square")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(Color.blue)
                .lineLimit(1)
                .truncationMode(.middle)
        }
    }
}
