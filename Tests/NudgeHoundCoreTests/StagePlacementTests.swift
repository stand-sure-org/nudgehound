#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation
import NudgeHoundCore
import XCTest

final class StagePlacementTests: XCTestCase {
    private let dog = CGSize(width: 380, height: 260)
    private let visible = CGRect(x: 0, y: 0, width: 2560, height: 1415)
    private let window = CGRect(x: 400, y: 300, width: 1200, height: 800)

    func testFreshAndReturningDogsUseTheCorner() {
        XCTAssertNil(self.place(nil))
        XCTAssertNil(self.place(.returns))
    }

    func testNoWindowMeansTheCorner() {
        XCTAssertNil(StagePlacement.dogFrame(stage: .sitsOnWindow, window: nil, dogSize: self.dog, visible: self.visible))
    }

    func testPawPrintsEndWithTheDogInsideTheWindowsBottomRight() throws {
        let frame = try XCTUnwrap(self.place(.pawPrints))

        XCTAssertEqual(frame.maxX, self.window.maxX - StagePlacement.inset)
        XCTAssertEqual(frame.minY, self.window.minY + StagePlacement.inset)
    }

    func testSittingPutsTheDogsFeetOnTheTitleBar() throws {
        let frame = try XCTUnwrap(self.place(.sitsOnWindow))

        XCTAssertEqual(frame.minY, self.window.maxY - StagePlacement.titleBarDrop)
        XCTAssertEqual(frame.maxX, self.window.maxX - StagePlacement.inset)
    }

    func testTheDogStaysOnScreenWhenTheWindowIsAtTheTop() throws {
        let high = CGRect(x: 400, y: 615, width: 1200, height: 800)
        let frame = try XCTUnwrap(StagePlacement.dogFrame(stage: .sitsOnWindow, window: high, dogSize: self.dog, visible: self.visible))

        XCTAssertEqual(frame.maxY, self.visible.maxY)
    }

    func testTheDogStaysOnScreenWhenTheWindowHangsOffTheRight() throws {
        let wide = CGRect(x: 2200, y: 300, width: 1200, height: 800)
        let frame = try XCTUnwrap(StagePlacement.dogFrame(stage: .pawPrints, window: wide, dogSize: self.dog, visible: self.visible))

        XCTAssertEqual(frame.maxX, self.visible.maxX)
    }

    func testPawTrailCrossesFromTheLeftAndStopsShortOfTheDog() {
        let steps = PawTrail.steps(across: CGSize(width: 1200, height: 800), stopBefore: 380, spacing: 60)

        XCTAssertGreaterThan(steps.count, 10)
        XCTAssertEqual(steps.first?.x, 60)
        XCTAssertLessThanOrEqual(steps.last?.x ?? .infinity, 1200 - 380)
        XCTAssertEqual(steps.map(\.left), steps.indices.map { $0.isMultiple(of: 2) })
    }

    func testPawTrailIsEmptyWhenThereIsNoRoom() {
        XCTAssertEqual(PawTrail.steps(across: CGSize(width: 400, height: 300), stopBefore: 380, spacing: 60), [])
    }

    private func place(_ stage: EscalationStage?) -> CGRect? {
        StagePlacement.dogFrame(stage: stage, window: self.window, dogSize: self.dog, visible: self.visible)
    }
}
