import Combine
@testable import FavoriteFeature
import RestaurantModule
import XCTest

private final class StubFavoriteRepo: FavoriteRestaurantRepositoryProtocol {
    let subject = CurrentValueSubject<[RestaurantModel], Never>([])

    func observeFavorites() -> AnyPublisher<[RestaurantModel], Never> { subject.eraseToAnyPublisher() }
    func isFavorite(id: String) -> AnyPublisher<Bool, Never> {
        subject.map { $0.contains { $0.id == id } }.eraseToAnyPublisher()
    }
    func toggleFavorite(restaurant: RestaurantModel) -> AnyPublisher<Bool, Error> {
        Just(true).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
    func removeFavorite(id: String) -> AnyPublisher<Void, Error> {
        var list = subject.value
        list.removeAll { $0.id == id }
        subject.send(list)
        return Just(()).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
}

final class FavoriteFeatureTests: XCTestCase {
    private var cancellables: Set<AnyCancellable> = []

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    func testObservesAndRemovesFavorite() {
        let repo = StubFavoriteRepo()
        let item = RestaurantModel(id: "1", name: "Kafe", description: "", pictureId: "1", city: "Medan", rating: 4.5)
        repo.subject.send([item])
        let viewModel = FavoriteViewModel(favoriteRepository: repo)

        let populatedExp = expectation(description: "Favorites populated")
        viewModel.$favorites
            .first { $0.count == 1 }
            .sink { _ in populatedExp.fulfill() }
            .store(in: &cancellables)
        wait(for: [populatedExp], timeout: 2.0)

        let removedExp = expectation(description: "Favorites removed")
        viewModel.$favorites
            .first { $0.isEmpty }
            .sink { _ in removedExp.fulfill() }
            .store(in: &cancellables)
        viewModel.removeFavorite(id: "1")
        wait(for: [removedExp], timeout: 2.0)
        XCTAssertTrue(viewModel.favorites.isEmpty)
    }

    func testFavoriteViewModelDeallocatesWithoutRetainCycle() {
        weak var weakVM: FavoriteViewModel?
        let repo = StubFavoriteRepo()

        autoreleasepool {
            let vm = FavoriteViewModel(favoriteRepository: repo)
            weakVM = vm
            XCTAssertNotNil(weakVM)
        }

        XCTAssertNil(weakVM)
    }
}
