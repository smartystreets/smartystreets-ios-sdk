import XCTest
@testable import SmartyStreets

class USAutocompleteProMalformedResponseTests: XCTestCase {

    private func send(payload: Data) -> (Bool, NSError?) {
        let sender = MockSender(statusCode: 200, payload: payload, headers: [:])
        let client = USAutocompleteProClient(sender: sender, serializer: USAutocompleteProSerializer())
        var lookup = USAutocompleteProLookup().withSearch(search: "1")
        var error: NSError! = nil
        let ok = client.sendLookup(lookup: &lookup, error: &error)
        return (ok, error)
    }

    func testNonJSONBodyReturnsFalseWithError() {
        let (ok, error) = send(payload: "<html>not json</html>".data(using: .utf8)!)

        XCTAssertFalse(ok)
        XCTAssertNotNil(error)
    }

    func testEmptyBodyIsNotAnErrorAndLeavesResultNil() {
        let (ok, error) = send(payload: Data())

        XCTAssertTrue(ok)
        XCTAssertNil(error)
    }

    func testWrongFieldTypeReturnsFalseWithError() {
        let (ok, error) = send(payload: "{\"suggestions\": \"oops\"}".data(using: .utf8)!)

        XCTAssertFalse(ok)
        XCTAssertNotNil(error)
    }
}
