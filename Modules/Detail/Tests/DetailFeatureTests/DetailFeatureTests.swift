import Combine
@testable import DetailFeature
import MakanDuluCore
import RestaurantModule
import XCTest

private final class MockFavoriteRepo: FavoriteRestaurantRepositoryProtocol {
    let subject = CurrentValueSubject<[RestaurantModel], Never>([])

    func observeFavorites() -> AnyPublisher<[RestaurantModel], Never> {
        subject.eraseToAnyPublisher()
    }

    func isFavorite(id: String) -> AnyPublisher<Bool, Never> {
        subject.map { $0.contains { $0.id == id } }.eraseToAnyPublisher()
    }

    func toggleFavorite(restaurant: RestaurantModel) -> AnyPublisher<Bool, Error> {
        var list = subject.value
        let isNowFavorite: Bool
        if list.contains(where: { $0.id == restaurant.id }) {
            list.removeAll { $0.id == restaurant.id }
            isNowFavorite = false
        } else {
            list.append(restaurant)
            isNowFavorite = true
        }
        subject.send(list)
        return Just(isNowFavorite).setFailureType(to: Error.self).eraseToAnyPublisher()
    }

    func removeFavorite(id: String) -> AnyPublisher<Void, Error> {
        var list = subject.value
        list.removeAll { $0.id == id }
        subject.send(list)
        return Just(()).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
}

private final class MockDetailProfileRepo: ProfileRepositoryProtocol {
    let subject = CurrentValueSubject<UserProfileModel, Never>(.defaultProfile)

    func observeProfile() -> AnyPublisher<UserProfileModel, Never> { subject.eraseToAnyPublisher() }
    func getProfile() -> AnyPublisher<UserProfileModel, Never> { Just(subject.value).eraseToAnyPublisher() }
    func saveProfile(_ profile: UserProfileModel) -> AnyPublisher<UserProfileModel, Error> {
        Just(profile).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
    func resetProfile() -> AnyPublisher<UserProfileModel, Never> { Just(.defaultProfile).eraseToAnyPublisher() }
}

final class DetailFeatureTests: XCTestCase {
    private var cancellables: Set<AnyCancellable> = []

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    private func makeDetail() -> RestaurantDetailModel {
        RestaurantDetailModel(
            id: "r-1",
            name: "Melting Pot",
            description: "Lezat",
            city: "Medan",
            address: "Jl. Pandeglang 19",
            pictureId: "14",
            categories: ["Italia"],
            foods: ["Pasta"],
            drinks: ["Es Kopi"],
            rating: 4.2,
            customerReviews: []
        )
    }

    func testLoadsDetailTogglesFavoriteAndBuildsShareMessage() {
        let favRepo = MockFavoriteRepo()
        let profileRepo = MockDetailProfileRepo()
        let detail = makeDetail()
        let viewModel = DetailViewModel(
            restaurantId: "r-1",
            detailUseCase: AnyUseCase { _ in
                Just(detail).setFailureType(to: Error.self).eraseToAnyPublisher()
            },
            addReviewUseCase: AnyUseCase { _ in
                Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
            },
            favoriteRepository: favRepo,
            profileRepository: profileRepo
        )

        let loadExp = expectation(description: "Loaded detail")
        viewModel.$state
            .first { $0.value != nil }
            .sink { _ in loadExp.fulfill() }
            .store(in: &cancellables)
        viewModel.loadIfNeeded()
        wait(for: [loadExp], timeout: 2.0)

        let favExp = expectation(description: "Toggled favorite")
        viewModel.$isFavorite
            .dropFirst()
            .first { $0 }
            .sink { _ in favExp.fulfill() }
            .store(in: &cancellables)
        viewModel.toggleFavorite()
        wait(for: [favExp], timeout: 2.0)
        XCTAssertTrue(viewModel.isFavorite)

        let share = viewModel.shareMessage(for: detail, template: "Check %@ in %@ (%@) - %@")
        XCTAssertEqual(share, "Check Melting Pot in Medan (4.2) - Jl. Pandeglang 19")
    }

    func testDetailViewModelDeallocatesWithoutRetainCycle() {
        weak var weakVM: DetailViewModel?
        let favRepo = MockFavoriteRepo()
        let profileRepo = MockDetailProfileRepo()

        autoreleasepool {
            let vm = DetailViewModel(
                restaurantId: "r-1",
                detailUseCase: AnyUseCase { _ in
                    Fail(error: AppError.networkUnavailable).eraseToAnyPublisher()
                },
                addReviewUseCase: AnyUseCase { _ in
                    Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
                },
                favoriteRepository: favRepo,
                profileRepository: profileRepo
            )
            weakVM = vm
            XCTAssertNotNil(weakVM)
        }

        XCTAssertNil(weakVM)
    }
}
