import Combine
@testable import HomeFeature
import MakanDuluCore
import RestaurantModule
import XCTest

final class HomeFeatureTests: XCTestCase {
    private var cancellables: Set<AnyCancellable> = []

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    func testCombineLatest4FiltersByCityMinRatingAndSorts() {
        let sample: [RestaurantModel] = [
            RestaurantModel(id: "1", name: "Kafe Kita", description: "", pictureId: "1", city: "Medan", rating: 3.8),
            RestaurantModel(id: "2", name: "Melting Pot", description: "", pictureId: "2", city: "Medan", rating: 4.2),
            RestaurantModel(id: "3", name: "Istana Emas", description: "", pictureId: "3", city: "Medan", rating: 4.6),
            RestaurantModel(id: "4", name: "Warung Bali", description: "", pictureId: "4", city: "Bali", rating: 4.8)
        ]

        let useCase = AnyUseCase<Void, HomeFeedResult> { _ in
            Just(HomeFeedResult(restaurants: sample, isFromOfflineCache: false))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        let viewModel = HomeViewModel(homeUseCase: useCase)

        let loadedExp = expectation(description: "Home loaded")
        viewModel.$state
            .first { $0.value != nil }
            .sink { _ in loadedExp.fulfill() }
            .store(in: &cancellables)

        viewModel.loadIfNeeded()
        wait(for: [loadedExp], timeout: 2.0)

        viewModel.selectCity("Medan")
        viewModel.selectRatingFilter(.fourPlus)
        viewModel.selectSortOption(.highestRating)
        XCTAssertEqual(viewModel.state.value?.map(\.id), ["3", "2"])

        viewModel.selectRatingFilter(.fourHalfPlus)
        XCTAssertEqual(viewModel.state.value?.map(\.id), ["3"])

        viewModel.resetFilters()
        XCTAssertEqual(viewModel.state.value?.count, 4)
    }

    func testErrorStateWhenUseCaseFails() {
        let failingUseCase = AnyUseCase<Void, HomeFeedResult> { _ in
            Fail(error: AppError.networkUnavailable).eraseToAnyPublisher()
        }
        let viewModel = HomeViewModel(homeUseCase: failingUseCase)

        let errExp = expectation(description: "Error emitted")
        viewModel.$state
            .first {
                if case .error = $0 { return true }
                return false
            }
            .sink { _ in errExp.fulfill() }
            .store(in: &cancellables)

        viewModel.loadIfNeeded()
        wait(for: [errExp], timeout: 2.0)
        if case .error = viewModel.state {
            XCTAssertTrue(true)
        } else {
            XCTFail("Expected error state")
        }
    }
}
