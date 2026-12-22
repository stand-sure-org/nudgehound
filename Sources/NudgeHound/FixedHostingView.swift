import AppKit
import SwiftUI

/// A hosting view that never resizes its window. By default NSHostingView grows the panel to the
/// content's ideal height, keeping the top edge, which pushed the dog below where it was placed.
@MainActor
enum FixedHostingView {
    static func make<Content: View>(_ content: Content) -> NSView {
        let view = NSHostingView(rootView: content)
        view.sizingOptions = []
        return view
    }
}
