@testable import MakanDuluCommon
import MakanDuluCore
import XCTest

final class MakanDuluCommonTests: XCTestCase {
    private let suiteName = "com.arielafriza.makandulu.common.tests"

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testLanguageManagerResolvesIndonesianAndEnglishStrings() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        let manager = LanguageManager(userDefaults: defaults)

        XCTAssertEqual(manager.language, .indonesian)
        XCTAssertEqual(manager.localized("tab.favorite"), "Favorit")
        XCTAssertEqual(manager.localized("home.filter.rating.title"), "Rating Minimal")

        manager.setLanguage(.english)
        XCTAssertEqual(manager.language, .english)
        XCTAssertEqual(manager.localized("tab.favorite"), "Favorites")
        XCTAssertEqual(manager.localized("home.filter.rating.title"), "Minimum Rating")

        let reloaded = LanguageManager(userDefaults: defaults)
        XCTAssertEqual(reloaded.language, .english)
    }

    func testLanguageManagerLocalizesAppError() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        let manager = LanguageManager(userDefaults: defaults)

        XCTAssertEqual(
            manager.localizedError(AppError.networkUnavailable),
            "Koneksi internet sedang bermasalah. Periksa jaringanmu lalu coba lagi."
        )
        manager.setLanguage(.english)
        XCTAssertEqual(
            manager.localizedError(AppError.networkUnavailable),
            "Internet connection seems unstable. Check your network and try again."
        )
        XCTAssertEqual(
            manager.localizedError(AppError.emptyInput("Custom message")),
            "Custom message"
        )
    }

    func testFormattedRatingUsesOneDecimalPlace() {
        XCTAssertEqual(AppTheme.formattedRating(4.2), "4.2")
        XCTAssertEqual(AppTheme.formattedRating(4.0), "4.0")
        XCTAssertEqual(AppTheme.formattedRating(4.65), "4.7")
    }
}
