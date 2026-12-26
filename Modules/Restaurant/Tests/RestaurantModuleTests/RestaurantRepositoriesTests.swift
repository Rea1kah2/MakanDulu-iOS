import Combine
import MakanDuluCore
@testable import RestaurantModule
import XCTest

private final class StubRemoteDataSource: RemoteDataSourceProtocol {
    var listResult: Result<[RestaurantItemResponse], Error> = .success([])

    func fetchRestaurants() -> AnyPublisher<[RestaurantItemResponse], Error> {
        listResult.publisher.eraseToAnyPublisher()
    }

    func searchRestaurants(query: String) -> AnyPublisher<[RestaurantItemResponse], Error> {
        Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
    }

    func fetchRestaurantDetail(id: String) -> AnyPublisher<RestaurantDetailResponse, Error> {
        Fail(error: AppError.networkUnavailable).eraseToAnyPublisher()
    }

    func addReview(request: AddReviewRequest) -> AnyPublisher<[CustomerReviewResponse], Error> {
        Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
}

final class RestaurantRepositoriesTests: XCTestCase {
    private let defaultsSuite = "com.arielafriza.makandulu.restaurant.tests"
    private var cancellables: Set<AnyCancellable> = []

    override func tearDown() {
        UserDefaults.standard.removePersistentDomain(forName: defaultsSuite)
        cancellables.removeAll()
        super.tearDown()
    }

    func testOnlineFetchCachesAndOfflineFallsBackToCoreData() {
        let stack = CoreDataStack(inMemory: true)
        let local = LocalDataSource(stack: stack)
        let remote = StubRemoteDataSource()
        remote.listResult = .success([
            RestaurantItemResponse(
                id: "1",
                name: "Melting Pot",
                description: "Lezat",
                pictureId: "14",
                city: "Medan",
                rating: 4.2
            )
        ])
        let sut = GetRestaurantsRepository(remoteDataSource: remote, localDataSource: local)

        let onlineExp = expectation(description: "Online loaded")
        var onlineFeed: HomeFeedResult?
        sut.execute(request: nil)
            .sink(receiveCompletion: { _ in }, receiveValue: {
                onlineFeed = $0
                onlineExp.fulfill()
            })
            .store(in: &cancellables)
        wait(for: [onlineExp], timeout: 2.0)
        XCTAssertEqual(onlineFeed?.isFromOfflineCache, false)
        XCTAssertEqual(onlineFeed?.restaurants.first?.smallImageURL?.lastPathComponent, "14")

        remote.listResult = .failure(AppError.networkUnavailable)
        let offlineExp = expectation(description: "Offline fallback")
        var offlineFeed: HomeFeedResult?
        sut.execute(request: nil)
            .sink(receiveCompletion: { _ in }, receiveValue: {
                offlineFeed = $0
                offlineExp.fulfill()
            })
            .store(in: &cancellables)
        wait(for: [offlineExp], timeout: 2.0)
        XCTAssertEqual(offlineFeed?.isFromOfflineCache, true)
        XCTAssertEqual(offlineFeed?.restaurants.first?.name, "Melting Pot")
    }

    func testRecentSearchDeduplicatesAndLimitsCount() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: defaultsSuite))
        let local = RecentSearchLocalDataSource(userDefaults: defaults, maxCount: 3)
        let sut = RecentSearchRepository(localDataSource: local)

        var latest: [String] = []
        sut.observeRecentSearches()
            .sink { latest = $0 }
            .store(in: &cancellables)

        sut.addSearch("Kafe")
        sut.addSearch("Medan")
        sut.addSearch("Mie & Kopi")
        sut.addSearch("kafe")
        sut.addSearch("Bali")

        XCTAssertEqual(latest, ["Bali", "kafe", "Mie & Kopi"])
        sut.removeSearch("kafe")
        XCTAssertEqual(latest, ["Bali", "Mie & Kopi"])
        sut.clearAll()
        XCTAssertTrue(latest.isEmpty)
    }

    func testProfileRepositoryFallsBackToSingleDefaultProfileWhenStorageEmpty() throws {
        let defaults = try XCTUnwrap(UserDefaults(suiteName: defaultsSuite))
        let local = ProfileLocalDataSource(userDefaults: defaults)
        let sut = ProfileRepository(localDataSource: local)

        let rawExp = expectation(description: "Storage empty emits nil")
        var rawDTO: UserProfileStorageDTO? = UserProfileStorageDTO(
            name: "Temp", role: "", bio: "", email: "", githubURL: "", linkedinURL: "", photoAssetName: ""
        )
        local.getProfile()
            .sink {
                rawDTO = $0
                rawExp.fulfill()
            }
            .store(in: &cancellables)
        wait(for: [rawExp], timeout: 1.0)
        XCTAssertNil(rawDTO)

        let repoExp = expectation(description: "Repository falls back to default")
        var profile: UserProfileModel?
        sut.getProfile()
            .sink {
                profile = $0
                repoExp.fulfill()
            }
            .store(in: &cancellables)
        wait(for: [repoExp], timeout: 1.0)
        XCTAssertEqual(profile, .defaultProfile)
    }
}
