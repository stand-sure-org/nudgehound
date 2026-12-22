import AppKit
import NudgeHoundCore
import SwiftUI

struct PuddleView: View {
    static let growSeconds = 60.0
    static let tint = Color(red: 0.96, green: 0.84, blue: 0.28)

    @State private var progress = 0.0

    var body: some View {
        GeometryReader { proxy in
            self.puddle(in: proxy.size)
        }
        .task { await self.grow() }
    }

    private func puddle(in size: CGSize) -> some View {
        let puddle = PuddleGrowth.size(in: size, progress: self.progress)
        return ZStack {
            ForEach(PuddleGrowth.lobes.indices, id: \.self) { index in
                self.blob(puddle, PuddleGrowth.lobes[index])
            }
        }
        .foregroundStyle(Self.tint)
        .compositingGroup()
        .opacity(0.38)
        .position(x: self.centerX(puddle.width, in: size.width), y: size.height - puddle.height / 2 - 8)
    }

    private func blob(_ puddle: CGSize, _ lobe: PuddleLobe) -> some View {
        Ellipse()
            .frame(width: puddle.width * lobe.width, height: puddle.height * lobe.height)
            .offset(x: puddle.width * lobe.x, y: puddle.height * lobe.y)
    }

    private func centerX(_ width: CGFloat, in available: CGFloat) -> CGFloat {
        let wanted = available - StagePlacement.stackedSize.width / 2
        return min(max(wanted, width / 2), available - width / 2)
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
