#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation
import NudgeHoundCore
import XCTest

final class WindowGeometryTests: XCTestCase {
    private let minimum = CGSize(width: 400, height: 300)

    func testPicksTheFirstNormalWindowOfTheFrontmostApp() {
        let windows = [
            WindowInfo(ownerPID: 9, layer: 25, bounds: CGRect(x: 0, y: 0, width: 1000, height: 30)),
            WindowInfo(ownerPID: 7, layer: 0, bounds: CGRect(x: 10, y: 10, width: 800, height: 600)),
            WindowInfo(ownerPID: 9, layer: 0, bounds: CGRect(x: 100, y: 50, width: 900, height: 700)),
            WindowInfo(ownerPID: 9, layer: 0, bounds: CGRect(x: 0, y: 0, width: 1200, height: 800)),
        ]

        let picked = FrontWindowPicker.pick(windows, frontmostPID: 9, ownPID: 1, minimum: self.minimum)

        XCTAssertEqual(picked, CGRect(x: 100, y: 50, width: 900, height: 700))
    }

    func testSkipsSmallWindowsAndOurOwn() {
        let windows = [
            WindowInfo(ownerPID: 9, layer: 0, bounds: CGRect(x: 0, y: 0, width: 300, height: 200)),
            WindowInfo(ownerPID: 9, layer: 0, bounds: CGRect(x: 0, y: 0, width: 500, height: 400)),
        ]

        XCTAssertEqual(FrontWindowPicker.pick(windows, frontmostPID: 9, ownPID: 1, minimum: self.minimum)?.width, 500)
        XCTAssertNil(FrontWindowPicker.pick(windows, frontmostPID: 9, ownPID: 9, minimum: self.minimum))
        XCTAssertNil(FrontWindowPicker.pick(windows, frontmostPID: nil, ownPID: 1, minimum: self.minimum))
    }

    func testFlipsTopLeftWindowBoundsIntoAppKitCoordinates() {
        let cg = CGRect(x: 100, y: 50, width: 900, height: 700)

        let flipped = ScreenGeometry.appKitRect(fromCG: cg, primaryHeight: 1440)

        XCTAssertEqual(flipped, CGRect(x: 100, y: 690, width: 900, height: 700))
    }

    func testFlipWorksForADisplayAboveThePrimary() {
        let cg = CGRect(x: 0, y: -1000, width: 800, height: 600)

        XCTAssertEqual(ScreenGeometry.appKitRect(fromCG: cg, primaryHeight: 1440).minY, 1840)
    }
}
