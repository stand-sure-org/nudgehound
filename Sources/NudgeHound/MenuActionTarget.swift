import AppKit

@MainActor
final class MenuActionTarget: NSObject {
    private let handler: @MainActor () -> Void

    init(_ handler: @escaping @MainActor () -> Void) {
        self.handler = handler
        super.init()
    }

    @objc func fire() {
        self.handler()
    }
}
