import AppKit
import NudgeHoundCore
import SwiftUI

struct PawPrintsView: View {
    static let spacing: CGFloat = 70
    static let toeOut: Double = 10

    @State private var shown = 0

    var body: some View {
        GeometryReader { proxy in
            let steps = self.steps(in: proxy.size)
            ZStack(alignment: .topLeading) {
                ForEach(Array(steps.prefix(self.shown).enumerated()), id: \.offset) { _, step in
                    PawPrint()
                        .rotationEffect(.degrees(90 + (step.left ? -Self.toeOut : Self.toeOut)))
                        .position(x: step.x, y: step.y)
                }
            }
            .task(id: steps.count) { await self.walk(to: steps.count) }
        }
    }

    private func steps(in size: CGSize) -> [PawStep] {
        PawTrail.steps(across: size, stopBefore: StagePlacement.stackedSize.width, spacing: Self.spacing)
    }

    private func walk(to count: Int) async {
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            self.shown = count
            return
        }
        while self.shown < count, !Task.isCancelled {
            withAnimation(.easeOut(duration: 0.2)) { self.shown += 1 }
            try? await Task.sleep(for: .milliseconds(160))
        }
    }
}
