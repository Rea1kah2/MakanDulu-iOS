import Foundation

public struct RestaurantModel: Identifiable, Equatable, Hashable {
    public let id: String
    public let name: String
    public let description: String
    public let pictureId: String
    public let city: String
    public let rating: Double
    public let smallImageURL: URL?
    public let mediumImageURL: URL?
    public let largeImageURL: URL?

    public init(
        id: String,
        name: String,
        description: String,
        pictureId: String,
        city: String,
        rating: Double,
        smallImageURL: URL? = nil,
        mediumImageURL: URL? = nil,
        largeImageURL: URL? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.pictureId = pictureId
        self.city = city
        self.rating = rating
        self.smallImageURL = smallImageURL
        self.mediumImageURL = mediumImageURL
        self.largeImageURL = largeImageURL
    }
}

public enum RestaurantSortOption: String, CaseIterable, Identifiable {
    case recommended
    case highestRating
    case nameAscending

    public var id: String { rawValue }

    public var localizationKey: String {
        switch self {
        case .recommended:
            return "home.sort.recommended"
        case .highestRating:
            return "home.sort.highest_rating"
        case .nameAscending:
            return "home.sort.name_ascending"
        }
    }
}

public enum RatingFilterOption: String, CaseIterable, Identifiable {
    case all
    case fourPlus
    case fourHalfPlus

    public var id: String { rawValue }

    public var minRating: Double {
        switch self {
        case .all:
            return 0.0
        case .fourPlus:
            return 4.0
        case .fourHalfPlus:
            return 4.5
        }
    }

    public var localizationKey: String {
        switch self {
        case .all:
            return "home.filter.rating.all"
        case .fourPlus:
            return "home.filter.rating.four_plus"
        case .fourHalfPlus:
            return "home.filter.rating.four_half_plus"
        }
    }
}

public struct HomeFeedResult: Equatable {
    public let restaurants: [RestaurantModel]
    public let isFromOfflineCache: Bool

    public init(restaurants: [RestaurantModel], isFromOfflineCache: Bool) {
        self.restaurants = restaurants
        self.isFromOfflineCache = isFromOfflineCache
    }
}
