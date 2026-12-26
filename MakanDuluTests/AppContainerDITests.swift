@testable import MakanDulu
import XCTest

final class AppContainerDITests: XCTestCase {
    func testContainerResolvesAllFeatureViewModelsAndLanguageManager() {
        let container = AppContainer()

        let languageManager = container.resolveLanguageManager()
        let homeVM = container.resolveHomeViewModel()
        let searchVM = container.resolveSearchViewModel()
        let favoriteVM = container.resolveFavoriteViewModel()
        let aboutVM = container.resolveAboutViewModel()
        let detailVM = container.resolveDetailViewModel(restaurantId: "rqdv5juczeskfw1e867")

        XCTAssertNotNil(languageManager)
        XCTAssertNotNil(homeVM)
        XCTAssertNotNil(searchVM)
        XCTAssertNotNil(favoriteVM)
        XCTAssertNotNil(aboutVM)
        XCTAssertEqual(detailVM.restaurantId, "rqdv5juczeskfw1e867")
    }

    func testLanguageManagerIsSharedSingletonInContainer() {
        let container = AppContainer()
        let first = container.resolveLanguageManager()
        let second = container.resolveLanguageManager()
        XCTAssertTrue(first === second)
    }
}
