import NudgeHoundCore
import SwiftUI

struct DogView: View {
    let nudge: Nudge
    let stage: EscalationStage?
    let wiggleAfter: Double?
    let onDismiss: @MainActor () -> Void

    @State private var arrived = false
    @State private var wagging = false
    @State private var bouncing = false
    @State private var shuffle: CGFloat = 0
    @State private var needsOut = false

    var body: some View {
        self.layout {
            SpeechBubble(
                text: self.nudge.message,
                nag: self.needsOut ? Escalation.needsOutLine : self.nudge.escalation?.line,
                symbol: self.pose.symbol,
                caller: self.nudge.caller,
                linkLabel: self.nudge.link?.label
            )
            DogFigure(pose: self.pose, wagging: self.wagging, marking: self.stage == .marks, crossing: self.needsOut)
                .frame(width: 180, height: 130)
                .offset(x: self.shuffle, y: self.bouncing ? -22 : 0)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        .offset(x: self.arrived ? 0 : 420)
        .contentShape(Rectangle())
        .onTapGesture { self.clicked() }
        .onAppear { self.arrive() }
        .task { await self.knockWhileShown() }
        .task { await self.waitUntilNeedsOut() }
    }

    private var layout: AnyLayout {
        OverlayPlacement.bubbleBeside(self.stage)
            ? AnyLayout(HStackLayout(alignment: .bottom, spacing: 8))
            : AnyLayout(VStackLayout(alignment: .trailing, spacing: 6))
    }

    private var pose: DogPose {
        DogPose(kind: self.nudge.kind, pose: self.nudge.pose)
    }

    private func clicked() {
        if let link = self.nudge.link {
            LinkOpener.open(link)
        }
        self.onDismiss()
    }

    private func arrive() {
        withAnimation(.spring(duration: 0.9, bounce: 0.3)) {
            self.arrived = true
        }
        withAnimation(.easeInOut(duration: 0.18).repeatForever(autoreverses: true)) {
            self.wagging = true
        }
    }

    private func knockWhileShown() async {
        guard self.nudge.urgency.knocks else {
            return
        }
        while !Task.isCancelled {
            if self.needsOut {
                await self.doTheDance()
            } else {
                await self.knockThreeTimes()
                try? await Task.sleep(for: .seconds(2.4))
            }
        }
    }

    private func waitUntilNeedsOut() async {
        guard let delay = self.wiggleAfter else {
            return
        }
        try? await Task.sleep(for: .seconds(delay))
        guard !Task.isCancelled else {
            return
        }
        withAnimation(.spring(duration: 0.3)) { self.needsOut = true }
    }

    private func doTheDance() async {
        for step: CGFloat in [-8, 8, -8, 8, -8, 8, 0] {
            withAnimation(.easeInOut(duration: 0.09)) {
                self.shuffle = step
                self.bouncing.toggle()
            }
            try? await Task.sleep(for: .milliseconds(100))
        }
        withAnimation(.easeIn(duration: 0.1)) { self.bouncing = false }
        try? await Task.sleep(for: .milliseconds(500))
    }

    private func knockThreeTimes() async {
        for step: CGFloat in [-18, 18, 0] {
            withAnimation(.easeOut(duration: 0.14)) {
                self.bouncing = true
                self.shuffle = step
            }
            try? await Task.sleep(for: .milliseconds(140))
            withAnimation(.easeIn(duration: 0.14)) { self.bouncing = false }
            try? await Task.sleep(for: .milliseconds(160))
        }
    }
}
