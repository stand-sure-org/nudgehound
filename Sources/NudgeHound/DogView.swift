import NudgeHoundCore
import SwiftUI

struct DogView: View {
    let nudge: Nudge
    let onDismiss: @MainActor () -> Void

    @State private var arrived = false
    @State private var wagging = false
    @State private var bouncing = false

    var body: some View {
        VStack(alignment: .trailing, spacing: 6) {
            SpeechBubble(text: self.nudge.message, symbol: self.pose.symbol, caller: self.nudge.caller)
            DogFigure(pose: self.pose, wagging: self.wagging)
                .frame(width: 180, height: 130)
                .offset(y: self.bouncing ? -34 : 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .offset(x: self.arrived ? 0 : 420)
        .contentShape(Rectangle())
        .onTapGesture { self.onDismiss() }
        .onAppear { self.arrive() }
    }

    private var pose: DogPose {
        DogPose(kind: self.nudge.kind, pose: self.nudge.pose)
    }

    private func arrive() {
        withAnimation(.spring(duration: 0.9, bounce: 0.3)) {
            self.arrived = true
        }
        withAnimation(.easeInOut(duration: 0.18).repeatForever(autoreverses: true)) {
            self.wagging = true
        }
        if self.nudge.urgency.knocks {
            withAnimation(.easeOut(duration: 0.28).repeatForever(autoreverses: true)) {
                self.bouncing = true
            }
        }
    }
}
