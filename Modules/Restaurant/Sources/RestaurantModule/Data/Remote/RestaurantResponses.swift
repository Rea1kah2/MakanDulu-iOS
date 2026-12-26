import Foundation
import MakanDuluCore

public struct RestaurantListResponse: Decodable, APIResponseProtocol {
    public let error: Bool?
    public let message: String?
    public let count: Int?
    public let founded: Int?
    public let restaurants: [RestaurantItemResponse]?
}

public struct RestaurantItemResponse: Decodable {
    public let id: String?
    public let name: String?
    public let description: String?
    public let pictureId: String?
    public let city: String?
    public let rating: Double?

    public init(
        id: String?,
        name: String?,
        description: String?,
        pictureId: String?,
        city: String?,
        rating: Double?
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.pictureId = pictureId
        self.city = city
        self.rating = rating
    }
}

public struct RestaurantDetailWrapperResponse: Decodable, APIResponseProtocol {
    public let error: Bool?
    public let message: String?
    public let restaurant: RestaurantDetailResponse?
}

public struct RestaurantDetailResponse: Decodable {
    public let id: String?
    public let name: String?
    public let description: String?
    public let city: String?
    public let address: String?
    public let pictureId: String?
    public let categories: [CategoryResponse]?
    public let menus: MenusResponse?
    public let rating: Double?
    public let customerReviews: [CustomerReviewResponse]?

    public init(
        id: String?,
        name: String?,
        description: String?,
        city: String?,
        address: String?,
        pictureId: String?,
        categories: [CategoryResponse]?,
        menus: MenusResponse?,
        rating: Double?,
        customerReviews: [CustomerReviewResponse]?
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.city = city
        self.address = address
        self.pictureId = pictureId
        self.categories = categories
        self.menus = menus
        self.rating = rating
        self.customerReviews = customerReviews
    }
}

public struct CategoryResponse: Decodable {
    public let name: String?

    public init(name: String?) {
        self.name = name
    }
}

public struct MenusResponse: Decodable {
    public let foods: [MenuItemResponse]?
    public let drinks: [MenuItemResponse]?

    public init(foods: [MenuItemResponse]?, drinks: [MenuItemResponse]?) {
        self.foods = foods
        self.drinks = drinks
    }
}

public struct MenuItemResponse: Decodable {
    public let name: String?

    public init(name: String?) {
        self.name = name
    }
}

public struct CustomerReviewResponse: Decodable {
    public let name: String?
    public let review: String?
    public let date: String?

    public init(name: String?, review: String?, date: String?) {
        self.name = name
        self.review = review
        self.date = date
    }
}

public struct AddReviewResponse: Decodable, APIResponseProtocol {
    public let error: Bool?
    public let message: String?
    public let customerReviews: [CustomerReviewResponse]?
}
