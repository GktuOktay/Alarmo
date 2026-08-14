import XCTest
@testable import AlarmApp_iOS

final class WidgetDeepLinkTests: XCTestCase {
    func testWakeConfirmLinkCarriesGroupId() throws {
        let groupId = UUID()
        let url = try XCTUnwrap(URL(string: "alarmo://wake-confirm/\(groupId.uuidString)"))

        XCTAssertEqual(WidgetDeepLink(url: url), .confirmWake(groupId: groupId))
    }

    func testOpenAlarmsLink() throws {
        let url = try XCTUnwrap(URL(string: "alarmo://alarms"))

        XCTAssertEqual(WidgetDeepLink(url: url), .openAlarms)
    }

    /// A malformed id must not resolve to some other group's confirm.
    func testMalformedGroupIdIsRejected() throws {
        let url = try XCTUnwrap(URL(string: "alarmo://wake-confirm/not-a-uuid"))

        XCTAssertNil(WidgetDeepLink(url: url))
    }

    func testMissingGroupIdIsRejected() throws {
        let url = try XCTUnwrap(URL(string: "alarmo://wake-confirm"))

        XCTAssertNil(WidgetDeepLink(url: url))
    }

    func testForeignSchemeIsRejected() throws {
        let url = try XCTUnwrap(URL(string: "https://wake-confirm/\(UUID().uuidString)"))

        XCTAssertNil(WidgetDeepLink(url: url))
    }

    func testUnknownHostIsRejected() throws {
        let url = try XCTUnwrap(URL(string: "alarmo://settings"))

        XCTAssertNil(WidgetDeepLink(url: url))
    }
}
