import AppKit
import NudgeHoundCore
import SwiftUI

struct PuddleView: View {
    static let growSeconds = 60.0
    static let tint = Color(red: 0.96, green: 0.84, blue: 0.28)

    let size: CGSize
    let dogWidth: CGFloat

    @State private var progress = 0.0

    var body: some View {
        let puddle = PuddleGrowth.size(in: self.size, progress: self.progress)
        ZStack {
            Ellipse().frame(width: puddle.width, height: puddle.height)
            Ellipse().frame(width: puddle.width * 0.45, height: puddle.height * 0.7).offset(x: -puddle.width * 0.38, y: -puddle.height * 0.12)
            Ellipse().frame(width: puddle.width * 0.35, height: puddle.height * 0.55).offset(x: puddle.width * 0.36, y: puddle.height * 0.1)
        }
        .foregroundStyle(Self.tint)
        .compositingGroup()
        .opacity(0.38)
        .position(x: self.centerX(puddle.width), y: self.size.height - puddle.height / 2 - 8)
        .frame(width: self.size.width, height: self.size.height)
        .task { await self.grow() }
    }

    private func centerX(_ width: CGFloat) -> CGFloat {
        let wanted = self.size.width - self.dogWidth / 2
        return min(max(wanted, width / 2), self.size.width - width / 2)
    }

    private func grow() async {
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            self.progress = 1
            return
        }
        let steps = 120
        for step in 1...steps where !Task.isCancelled {
            try? await Task.sleep(for: .seconds(Self.growSeconds / Double(steps)))
            withAnimation(.linear(duration: Self.growSeconds / Double(steps))) {
                self.progress = Double(step) / Double(steps)
            }
        }
    }
}
