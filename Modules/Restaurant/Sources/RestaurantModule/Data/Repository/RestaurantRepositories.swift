import Combine
import Foundation
import MakanDuluCore

public final class GetRestaurantsRepository: Repository {
    public typealias Request = Void
    public typealias Response = HomeFeedResult

    private let remoteDataSource: RemoteDataSourceProtocol
    private let localDataSource: LocalDataSourceProtocol

    public init(
        remoteDataSource: RemoteDataSourceProtocol,
        localDataSource: LocalDataSourceProtocol
    ) {
        self.remoteDataSource = remoteDataSource
        self.localDataSource = localDataSource
    }

    public func execute(request: Void?) -> AnyPublisher<HomeFeedResult, Error> {
        remoteDataSource.fetchRestaurants()
            .map { RestaurantMapper.mapRestaurantResponsesToDomains($0) }
            .flatMap { [weak self] restaurants -> AnyPublisher<HomeFeedResult, Error> in
                let result = HomeFeedResult(restaurants: restaurants, isFromOfflineCache: false)
                guard let self = self else {
                    return Just(result).setFailureType(to: Error.self).eraseToAnyPublisher()
                }
                let inputs = restaurants.map { RestaurantMapper.mapDomainToCacheInput($0) }
                return self.localDataSource.replaceCachedRestaurants(inputs)
                    .map { result }
                    .replaceError(with: result)
                    .setFailureType(to: Error.self)
                    .eraseToAnyPublisher()
            }
            .catch { [weak self] remoteError -> AnyPublisher<HomeFeedResult, Error> in
                guard let self = self else {
                    return Fail(error: remoteError).eraseToAnyPublisher()
                }
                return self.localDataSource.getCachedRestaurants()
                    .tryMap { entities -> HomeFeedResult in
                        let cached = RestaurantMapper.mapCachedEntitiesToDomains(entities)
                        guard !cached.isEmpty else {
                            throw remoteError
                        }
                        return HomeFeedResult(restaurants: cached, isFromOfflineCache: true)
                    }
                    .eraseToAnyPublisher()
            }
            .eraseToAnyPublisher()
    }
}

public final class SearchRestaurantsRepository: Repository {
    public typealias Request = String
    public typealias Response = [RestaurantModel]

    private let remoteDataSource: RemoteDataSourceProtocol

    public init(remoteDataSource: RemoteDataSourceProtocol) {
        self.remoteDataSource = remoteDataSource
    }

    public func execute(request: String?) -> AnyPublisher<[RestaurantModel], Error> {
        remoteDataSource.searchRestaurants(query: request ?? "")
            .map { RestaurantMapper.mapRestaurantResponsesToDomains($0) }
            .eraseToAnyPublisher()
    }
}

public final class GetRestaurantDetailRepository: Repository {
    public typealias Request = String
    public typealias Response = RestaurantDetailModel

    private let remoteDataSource: RemoteDataSourceProtocol

    public init(remoteDataSource: RemoteDataSourceProtocol) {
        self.remoteDataSource = remoteDataSource
    }

    public func execute(request: String?) -> AnyPublisher<RestaurantDetailModel, Error> {
        remoteDataSource.fetchRestaurantDetail(id: request ?? "")
            .map { RestaurantMapper.mapRestaurantDetailResponseToDomain($0) }
            .eraseToAnyPublisher()
    }
}

public final class AddReviewRepository: Repository {
    public typealias Request = AddReviewRequest
    public typealias Response = [CustomerReviewModel]

    private let remoteDataSource: RemoteDataSourceProtocol

    public init(remoteDataSource: RemoteDataSourceProtocol) {
        self.remoteDataSource = remoteDataSource
    }

    public func execute(request: AddReviewRequest?) -> AnyPublisher<[CustomerReviewModel], Error> {
        guard let request = request else {
            return Fail(error: AppError.emptyInput("Data ulasan tidak boleh kosong.")).eraseToAnyPublisher()
        }
        return remoteDataSource.addReview(request: request)
            .map { RestaurantMapper.mapCustomerReviewResponsesToDomains($0) }
            .eraseToAnyPublisher()
    }
}

public final class FavoriteRestaurantRepository: FavoriteRestaurantRepositoryProtocol {
    private let localDataSource: LocalDataSourceProtocol

    public init(localDataSource: LocalDataSourceProtocol) {
        self.localDataSource = localDataSource
    }

    public func observeFavorites() -> AnyPublisher<[RestaurantModel], Never> {
        localDataSource.observeFavorites()
            .map { RestaurantMapper.mapFavoriteEntitiesToDomains($0) }
            .eraseToAnyPublisher()
    }

    public func isFavorite(id: String) -> AnyPublisher<Bool, Never> {
        localDataSource.isFavorite(id: id)
    }

    public func toggleFavorite(restaurant: RestaurantModel) -> AnyPublisher<Bool, Error> {
        let input = RestaurantMapper.mapDomainToCacheInput(restaurant)
        return localDataSource.toggleFavorite(input: input)
    }

    public func removeFavorite(id: String) -> AnyPublisher<Void, Error> {
        localDataSource.removeFavorite(id: id)
    }
}

public final class RecentSearchRepository: RecentSearchRepositoryProtocol {
    private let localDataSource: RecentSearchLocalDataSourceProtocol

    public init(localDataSource: RecentSearchLocalDataSourceProtocol) {
        self.localDataSource = localDataSource
    }

    public func observeRecentSearches() -> AnyPublisher<[String], Never> {
        localDataSource.observeRecentSearches()
    }

    public func addSearch(_ query: String) {
        localDataSource.addSearch(query)
    }

    public func removeSearch(_ query: String) {
        localDataSource.removeSearch(query)
    }

    public func clearAll() {
        localDataSource.clearAll()
    }
}

public final class ProfileRepository: ProfileRepositoryProtocol {
    private let localDataSource: ProfileLocalDataSourceProtocol

    public init(localDataSource: ProfileLocalDataSourceProtocol) {
        self.localDataSource = localDataSource
    }

    public func observeProfile() -> AnyPublisher<UserProfileModel, Never> {
        localDataSource.observeProfile()
            .map { dto in
                dto.map { RestaurantMapper.mapProfileStorageToDomain($0) } ?? .defaultProfile
            }
            .eraseToAnyPublisher()
    }

    public func getProfile() -> AnyPublisher<UserProfileModel, Never> {
        localDataSource.getProfile()
            .map { dto in
                dto.map { RestaurantMapper.mapProfileStorageToDomain($0) } ?? .defaultProfile
            }
            .eraseToAnyPublisher()
    }

    public func saveProfile(_ profile: UserProfileModel) -> AnyPublisher<UserProfileModel, Error> {
        let dto = RestaurantMapper.mapProfileDomainToStorage(profile)
        return localDataSource.saveProfile(dto)
            .map { RestaurantMapper.mapProfileStorageToDomain($0) }
            .eraseToAnyPublisher()
    }

    public func resetProfile() -> AnyPublisher<UserProfileModel, Never> {
        localDataSource.resetProfile()
            .map { UserProfileModel.defaultProfile }
            .eraseToAnyPublisher()
    }
}
