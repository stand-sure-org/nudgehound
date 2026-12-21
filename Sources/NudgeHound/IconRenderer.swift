import AppKit
import SwiftUI

@MainActor
enum IconRenderer {
    static let flag = "--render-icon"

    static func requestedPath(in arguments: [String]) -> String? {
        guard let index = arguments.firstIndex(of: Self.flag), index + 1 < arguments.count else {
            return nil
        }
        return arguments[index + 1]
    }

    static func render(to path: String) -> Bool {
        let renderer = ImageRenderer(content: AppIcon())
        renderer.scale = 1
        guard let image = renderer.cgImage else {
            return false
        }
        let png = NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:])
        return (try? png?.write(to: URL(fileURLWithPath: path))) != nil
    }
}
