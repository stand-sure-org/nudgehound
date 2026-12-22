import AppKit
import NudgeHoundCore
import SwiftUI

struct PawPrintsView: View {
    static let spacing: CGFloat = 70

    let size: CGSize
    let reserved: CGFloat

    @State private var shown = 0

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(self.steps.prefix(self.shown).enumerated()), id: \.offset) { _, step in
                PawPrint()
                    .rotationEffect(.degrees(90))
                    .position(x: step.x, y: step.y)
            }
        }
        .frame(width: self.size.width, height: self.size.height, alignment: .topLeading)
        .task { await self.walk() }
    }

    private var steps: [PawStep] {
        PawTrail.steps(across: self.size, stopBefore: self.reserved, spacing: Self.spacing)
    }

    private func walk() async {
        if NSWorkspace.shared.accessibilityDisplayShouldReduceMotion {
            self.shown = self.steps.count
            return
        }
        while self.shown < self.steps.count, !Task.isCancelled {
            withAnimation(.easeOut(duration: 0.2)) { self.shown += 1 }
            try? await Task.sleep(for: .milliseconds(160))
        }
    }
}
