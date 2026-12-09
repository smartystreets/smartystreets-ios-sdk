import XCTest
@testable import SmartyStreets

class USAutocompleteMalformedResponseTests: XCTestCase {

    private func send(payload: Data) -> (Bool, NSError?) {
        let sender = MockSender(statusCode: 200, payload: payload, headers: [:])
        let client = USAutocompleteClient(sender: sender, serializer: USAutocompleteSerializer())
        var lookup = USAutocompleteLookup().withSearch(search: "1")
        var error: NSError! = nil
        let ok = client.sendLookup(lookup: &lookup, error: &error)
        return (ok, error)
    }

    func testNonJSONBodyReturnsFalseWithError() {
        let (ok, error) = send(payload: "<html>not json</html>".data(using: .utf8)!)

        XCTAssertFalse(ok)
        XCTAssertNotNil(error)
    }

    func testEmptyBodyReturnsFalseWithError() {
        let (ok, error) = send(payload: Data())

        XCTAssertFalse(ok)
        XCTAssertNotNil(error)
    }

    func testWrongFieldTypeReturnsFalseWithError() {
        let (ok, error) = send(payload: "{\"suggestions\": \"oops\"}".data(using: .utf8)!)

        XCTAssertFalse(ok)
        XCTAssertNotNil(error)
    }
}
