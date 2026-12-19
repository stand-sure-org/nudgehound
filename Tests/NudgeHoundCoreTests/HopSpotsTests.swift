import NudgeHoundCore
import XCTest

final class HopSpotsTests: XCTestCase {
    func testSpotsSpreadEvenlyAcrossTheSpan() {
        XCTAssertEqual(HopSpots.offsets(span: 1000, width: 200, count: 5), [0, 200, 400, 600, 800])
    }

    func testOneSpotSitsAtTheStart() {
        XCTAssertEqual(HopSpots.offsets(span: 1000, width: 200, count: 1), [0])
    }

    func testNarrowSpanKeepsTheDogInOnePlace() {
        XCTAssertEqual(HopSpots.offsets(span: 150, width: 200, count: 4), [0])
    }

    func testRouteGoesThereAndBack() {
        XCTAssertEqual(HopSpots.route(through: [0, 1, 2, 3]), [0, 1, 2, 3, 2, 1])
        XCTAssertEqual(HopSpots.route(through: [0]), [0])
    }
}
