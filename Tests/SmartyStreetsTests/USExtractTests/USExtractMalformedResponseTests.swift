import XCTest
@testable import SmartyStreets

class USExtractMalformedResponseTests: XCTestCase {

    private func send(payload: Data) -> (Bool, NSError?) {
        let sender = MockSender(statusCode: 200, payload: payload, headers: [:])
        let client = USExtractClient(sender: sender, serializer: USExtractSerializer())
        var lookup = USExtractLookup().withText(text: "Hello")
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

    func testNonObjectJSONReturnsFalseWithError() {
        let (ok, error) = send(payload: "[1, 2, 3]".data(using: .utf8)!)

        XCTAssertFalse(ok)
        XCTAssertNotNil(error)
    }

    func testValidObjectReturnsTrueAndSetsResult() {
        let sender = MockSender(statusCode: 200, payload: "{\"meta\":{},\"addresses\":[]}".data(using: .utf8)!, headers: [:])
        let client = USExtractClient(sender: sender, serializer: USExtractSerializer())
        var lookup = USExtractLookup().withText(text: "Hello")
        var error: NSError! = nil

        XCTAssertTrue(client.sendLookup(lookup: &lookup, error: &error))
        XCTAssertNil(error)
        XCTAssertNotNil(lookup.result)
    }

    func testWrongFieldTypeReturnsFalseWithError() {
        let (ok, error) = send(payload: "{\"addresses\": \"oops\"}".data(using: .utf8)!)

        XCTAssertFalse(ok)
        XCTAssertNotNil(error)
    }

    func testFullResponseDecodesAllFields() {
        let json = "{\"meta\":{\"lines\":1,\"unicode\":true,\"address_count\":2,\"verified_count\":3,\"bytes\":4,\"character_count\":5},\"addresses\":[{\"text\":\"6\",\"verified\":true,\"line\":7,\"start\":8,\"end\":9,\"api_output\":[]},{\"text\":\"10\"}]}"
        let sender = MockSender(statusCode: 200, payload: json.data(using: .utf8)!, headers: [:])
        let client = USExtractClient(sender: sender, serializer: USExtractSerializer())
        var lookup = USExtractLookup().withText(text: "Hello")
        var error: NSError! = nil

        XCTAssertTrue(client.sendLookup(lookup: &lookup, error: &error))
        let metadata = lookup.result?.metadata
        XCTAssertEqual(metadata?.lines, 1)
        XCTAssertEqual(metadata?.unicode, true)
        XCTAssertEqual(metadata?.addressCount, 2)
        XCTAssertEqual(metadata?.verifiedCount, 3)
        XCTAssertEqual(metadata?.bytes, 4)
        XCTAssertEqual(metadata?.characterCount, 5)
        XCTAssertEqual(lookup.result?.getAddressAtIndex(index: 0).text, "6")
        XCTAssertEqual(lookup.result?.getAddressAtIndex(index: 0).end, 9)
        XCTAssertNil(lookup.result?.getAddressAtIndex(index: 1).candidates)
    }

    func testMissingMetaAndAddressesAreNil() {
        let sender = MockSender(statusCode: 200, payload: "{}".data(using: .utf8)!, headers: [:])
        let client = USExtractClient(sender: sender, serializer: USExtractSerializer())
        var lookup = USExtractLookup().withText(text: "Hello")
        var error: NSError! = nil

        XCTAssertTrue(client.sendLookup(lookup: &lookup, error: &error))
        XCTAssertNotNil(lookup.result)
        XCTAssertNil(lookup.result?.metadata)
        XCTAssertNil(lookup.result?.addresses)
    }
}
