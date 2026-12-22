#if canImport(CoreGraphics)
import CoreGraphics
#endif
import Foundation
import NudgeHoundCore
import XCTest

final class StagePlacementTests: XCTestCase {
    private let visible = CGRect(x: 0, y: 0, width: 2560, height: 1415)
    private let window = CGRect(x: 400, y: 300, width: 1200, height: 800)

    func testFreshAndReturningDogsUseTheCorner() {
        XCTAssertNil(self.place(nil))
        XCTAssertNil(self.place(.returns))
    }

    func testDogSizeMatchesTheLayout() {
        XCTAssertEqual(StagePlacement.dogSize(for: nil), StagePlacement.stackedSize)
        XCTAssertEqual(StagePlacement.dogSize(for: .pawPrints), StagePlacement.stackedSize)
        XCTAssertEqual(StagePlacement.dogSize(for: .sitsOnWindow), StagePlacement.besideSize)
        XCTAssertTrue(StagePlacement.bubbleBeside(.sitsOnWindow))
        XCTAssertFalse(StagePlacement.bubbleBeside(.returns))
    }

    func testAWindowOnNoScreenFallsBackToTheCorner() {
        XCTAssertNil(StagePlacement.dogFrame(stage: .pawPrints, window: self.window, visible: nil))
    }

    func testNoWindowMeansTheCorner() {
        XCTAssertNil(StagePlacement.dogFrame(stage: .sitsOnWindow, window: nil, visible: self.visible))
    }

    func testPawPrintsEndWithTheDogInsideTheWindowsBottomRight() throws {
        let frame = try XCTUnwrap(self.place(.pawPrints))

        XCTAssertEqual(frame.maxX, self.window.maxX - StagePlacement.inset)
        XCTAssertEqual(frame.minY, self.window.minY + StagePlacement.inset)
        XCTAssertEqual(frame.size, StagePlacement.stackedSize)
    }

    func testSittingPutsTheDogsFeetOnTheTitleBar() throws {
        let frame = try XCTUnwrap(self.place(.sitsOnWindow))

        XCTAssertEqual(frame.minY, self.window.maxY - StagePlacement.titleBarDrop)
        XCTAssertEqual(frame.maxX, self.window.maxX - StagePlacement.inset)
        XCTAssertEqual(frame.size, StagePlacement.besideSize)
    }

    func testMarkingStandsTheDogAtTheWindowsBottomEdge() throws {
        let frame = try XCTUnwrap(self.place(.marks))

        XCTAssertEqual(frame.minY, self.window.minY + StagePlacement.inset)
    }

    func testPoliteModeTurnsMarkingIntoSitting() {
        XCTAssertEqual(EscalationStage.marks.rendered(polite: true), .sitsOnWindow)
        XCTAssertEqual(EscalationStage.marks.rendered(polite: false), .marks)
        XCTAssertEqual(EscalationStage.pawPrints.rendered(polite: true), .pawPrints)
    }

    func testMarkingStaysUntilClickedAndOtherStagesKeepTheirTime() {
        XCTAssertNil(EscalationStage.marks.displaySeconds(otherwise: 10))
        XCTAssertEqual(EscalationStage.sitsOnWindow.displaySeconds(otherwise: 10), 10)
        XCTAssertNil(EscalationStage.returns.displaySeconds(otherwise: nil))
    }

    func testPuddleStartsEmptyAndGrowsToItsCap() {
        let window = CGSize(width: 1200, height: 800)
        let sizes = stride(from: 0.0, through: 1.0, by: 0.25).map { PuddleGrowth.size(in: window, progress: $0) }

        XCTAssertEqual(sizes.first, .zero)
        XCTAssertEqual(sizes.map(\.width), sizes.map(\.width).sorted())
        let full = PuddleGrowth.area(of: sizes.last ?? .zero)
        XCTAssertEqual(full, PuddleGrowth.cap * 1200 * 800, accuracy: 1)
    }

    func testPuddleNeverOutgrowsANarrowWindow() {
        let size = PuddleGrowth.size(in: CGSize(width: 500, height: 900), progress: 1)

        XCTAssertLessThanOrEqual(size.width, 500)
        XCTAssertLessThanOrEqual(PuddleGrowth.area(of: size), PuddleGrowth.cap * 500 * 900 + 1)
    }

    func testPuddleLobesStayInsideThePuddlesBox() {
        let box = CGRect(x: -0.5, y: -0.5, width: 1, height: 1)

        XCTAssertFalse(PuddleGrowth.lobes.isEmpty)
        for lobe in PuddleGrowth.lobes {
            XCTAssertTrue(box.contains(lobe.unitFrame), "\(lobe)")
        }
    }

    func testPuddleProgressIsClamped() {
        let window = CGSize(width: 1200, height: 800)

        XCTAssertEqual(PuddleGrowth.size(in: window, progress: 2), PuddleGrowth.size(in: window, progress: 1))
        XCTAssertEqual(PuddleGrowth.size(in: window, progress: -1), .zero)
    }

    func testTheDogStaysOnScreenWhenTheWindowIsAtTheTop() throws {
        let high = CGRect(x: 400, y: 615, width: 1200, height: 800)
        let frame = try XCTUnwrap(StagePlacement.dogFrame(stage: .sitsOnWindow, window: high, visible: self.visible))

        XCTAssertEqual(frame.maxY, self.visible.maxY)
    }

    func testTheDogStaysOnScreenWhenTheWindowHangsOffTheRight() throws {
        let wide = CGRect(x: 2200, y: 300, width: 1200, height: 800)
        let frame = try XCTUnwrap(StagePlacement.dogFrame(stage: .pawPrints, window: wide, visible: self.visible))

        XCTAssertEqual(frame.maxX, self.visible.maxX)
    }

    func testPawTrailCrossesFromTheLeftAndStopsShortOfTheDog() {
        let steps = PawTrail.steps(across: CGSize(width: 1200, height: 800), stopBefore: StagePlacement.stackedSize.width, spacing: 60)

        XCTAssertGreaterThan(steps.count, 10)
        XCTAssertEqual(steps.first?.x, 60)
        XCTAssertLessThanOrEqual(steps.last?.x ?? .infinity, 1200 - StagePlacement.stackedSize.width)
        XCTAssertEqual(steps.map(\.left), steps.indices.map { $0.isMultiple(of: 2) })
    }

    func testPawTrailIsEmptyWhenThereIsNoRoom() {
        XCTAssertEqual(PawTrail.steps(across: CGSize(width: 400, height: 300), stopBefore: StagePlacement.stackedSize.width, spacing: 60), [])
    }

    private func place(_ stage: EscalationStage?) -> CGRect? {
        StagePlacement.dogFrame(stage: stage, window: self.window, visible: self.visible)
    }
}
