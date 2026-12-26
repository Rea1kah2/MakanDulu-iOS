import Combine
import MakanDuluCore
import RestaurantModule
@testable import SearchFeature
import XCTest

private final class MockRecentSearchRepository: RecentSearchRepositoryProtocol {
    let subject = CurrentValueSubject<[String], Never>([])

    func observeRecentSearches() -> AnyPublisher<[String], Never> {
        subject.eraseToAnyPublisher()
    }

    func addSearch(_ query: String) {
        var list = subject.value.filter { $0.caseInsensitiveCompare(query) != .orderedSame }
        list.insert(query, at: 0)
        subject.send(list)
    }

    func removeSearch(_ query: String) {
        subject.send(subject.value.filter { $0.caseInsensitiveCompare(query) != .orderedSame })
    }

    func clearAll() {
        subject.send([])
    }
}

final class SearchFeatureTests: XCTestCase {
    private var cancellables: Set<AnyCancellable> = []

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    func testRetryFlowsThroughSwitchToLatestAndIgnoresStaleResponse() {
        let retrySubject = PassthroughSubject<[RestaurantModel], Error>()
        let latestSubject = PassthroughSubject<[RestaurantModel], Error>()
        var callIndex = 0

        let useCase = AnyUseCase<String, [RestaurantModel]> { query in
            callIndex += 1
            if callIndex == 1 {
                return Fail(error: AppError.networkUnavailable).eraseToAnyPublisher()
            }
            if query == "Slow" {
                return retrySubject.eraseToAnyPublisher()
            }
            return latestSubject.eraseToAnyPublisher()
        }

        let recentRepo = MockRecentSearchRepository()
        let viewModel = SearchViewModel(
            searchUseCase: useCase,
            recentSearchRepository: recentRepo,
            scheduler: DispatchQueue.main,
            debounceInterval: .milliseconds(25)
        )

        let errExp = expectation(description: "Initial search failed")
        viewModel.$state
            .first {
                if case .error = $0 { return true }
                return false
            }
            .sink { _ in errExp.fulfill() }
            .store(in: &cancellables)

        viewModel.applySuggestion("Slow")
        wait(for: [errExp], timeout: 2.0)

        // Trigger retry (in-flight request A)
        viewModel.retryLastSearch()

        // New query cancels stale retry via switchToLatest
        let newSearchStarted = expectation(description: "Fast search loaded")
        let fastItem = Self.makeRestaurant(id: "fast", name: "Kafe Baru", city: "Bali", rating: 4.5)
        viewModel.$state
            .first { $0.value == [fastItem] }
            .sink { _ in newSearchStarted.fulfill() }
            .store(in: &cancellables)

        viewModel.applySuggestion("Fast")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
            latestSubject.send([fastItem])
            latestSubject.send(completion: .finished)

            let staleItem = Self.makeRestaurant(id: "stale", name: "Old", city: "Medan", rating: 3.0)
            retrySubject.send([staleItem])
            retrySubject.send(completion: .finished)
        }

        wait(for: [newSearchStarted], timeout: 2.0)
        XCTAssertEqual(viewModel.state.value, [fastItem])
        XCTAssertEqual(viewModel.recentSearches, ["Fast"])
    }

    private static func makeRestaurant(
        id: String,
        name: String,
        city: String,
        rating: Double
    ) -> RestaurantModel {
        RestaurantModel(id: id, name: name, description: "", pictureId: id, city: city, rating: rating)
    }

    func testSearchViewModelDeallocatesWithoutRetainCycle() {
        weak var weakVM: SearchViewModel<DispatchQueue>?
        let recentRepo = MockRecentSearchRepository()

        autoreleasepool {
            let useCase = AnyUseCase<String, [RestaurantModel]> { _ in
                Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
            }
            let vm = SearchViewModel(
                searchUseCase: useCase,
                recentSearchRepository: recentRepo,
                scheduler: DispatchQueue.main,
                debounceInterval: .milliseconds(25)
            )
            weakVM = vm
            XCTAssertNotNil(weakVM)
        }

        XCTAssertNil(weakVM)
    }
}
