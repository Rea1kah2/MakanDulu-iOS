import Combine
import Foundation

public protocol FavoriteRestaurantRepositoryProtocol {
    func observeFavorites() -> AnyPublisher<[RestaurantModel], Never>
    func isFavorite(id: String) -> AnyPublisher<Bool, Never>
    func toggleFavorite(restaurant: RestaurantModel) -> AnyPublisher<Bool, Error>
    func removeFavorite(id: String) -> AnyPublisher<Void, Error>
}

public protocol RecentSearchRepositoryProtocol {
    func observeRecentSearches() -> AnyPublisher<[String], Never>
    func addSearch(_ query: String)
    func removeSearch(_ query: String)
    func clearAll()
}

public protocol ProfileRepositoryProtocol {
    func observeProfile() -> AnyPublisher<UserProfileModel, Never>
    func getProfile() -> AnyPublisher<UserProfileModel, Never>
    func saveProfile(_ profile: UserProfileModel) -> AnyPublisher<UserProfileModel, Error>
    func resetProfile() -> AnyPublisher<UserProfileModel, Never>
}
