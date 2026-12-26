@testable import RestaurantModule
import XCTest

final class APIEndpointsAndMapperTests: XCTestCase {
    func testSearchURLEncodesAmpersandCharacter() throws {
        let url = try XCTUnwrap(APIEndpoints.searchURL(query: "Mie & Kopi"))
        XCTAssertEqual(
            url.absoluteString,
            "https://restaurant-api.dicoding.dev/search?q=Mie%20%26%20Kopi"
        )
    }

    func testMapperConstructsImageURLsInDataLayer() {
        let dto = RestaurantItemResponse(
            id: "r-1",
            name: "Melting Pot",
            description: "<p>Menu <b>modern</b></p>",
            pictureId: "14",
            city: "Medan",
            rating: 4.2
        )

        let mapped = RestaurantMapper.mapRestaurantResponsesToDomains([dto]).first

        XCTAssertEqual(
            mapped?.smallImageURL?.absoluteString,
            "https://restaurant-api.dicoding.dev/images/small/14"
        )
        XCTAssertEqual(
            mapped?.mediumImageURL?.absoluteString,
            "https://restaurant-api.dicoding.dev/images/medium/14"
        )
        XCTAssertEqual(
            mapped?.largeImageURL?.absoluteString,
            "https://restaurant-api.dicoding.dev/images/large/14"
        )
        XCTAssertEqual(mapped?.description, "Menu modern")
    }

    func testMapperHandlesAllNilFieldsSafely() {
        let dto = RestaurantItemResponse(
            id: "r-2",
            name: nil,
            description: nil,
            pictureId: nil,
            city: nil,
            rating: nil
        )
        let mapped = RestaurantMapper.mapRestaurantResponsesToDomains([dto]).first

        XCTAssertEqual(mapped?.name, "Tanpa Nama")
        XCTAssertEqual(mapped?.city, "Indonesia")
        XCTAssertEqual(mapped?.rating, 0.0)
        XCTAssertNil(mapped?.smallImageURL)
    }

    func testDateFormattingAndFallback() {
        XCTAssertTrue(RestaurantMapper.formatReviewDate("13 November 2019").contains("2019"))
        XCTAssertEqual(RestaurantMapper.formatReviewDate(""), "-")
        XCTAssertEqual(RestaurantMapper.formatReviewDate("Custom"), "Custom")
    }
}
