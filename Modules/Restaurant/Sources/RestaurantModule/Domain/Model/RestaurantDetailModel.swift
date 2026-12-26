import Foundation

public struct CustomerReviewModel: Identifiable, Equatable, Hashable {
    public let id: String
    public let name: String
    public let review: String
    public let dateText: String
    public let formattedDate: String

    public init(
        id: String,
        name: String,
        review: String,
        dateText: String,
        formattedDate: String
    ) {
        self.id = id
        self.name = name
        self.review = review
        self.dateText = dateText
        self.formattedDate = formattedDate
    }
}

public struct AddReviewRequest: Equatable {
    public let restaurantId: String
    public let name: String
    public let review: String

    public init(restaurantId: String, name: String, review: String) {
        self.restaurantId = restaurantId
        self.name = name
        self.review = review
    }
}

public struct RestaurantDetailModel: Identifiable, Equatable {
    public let id: String
    public let name: String
    public let description: String
    public let city: String
    public let address: String
    public let pictureId: String
    public let categories: [String]
    public let foods: [String]
    public let drinks: [String]
    public let rating: Double
    public let customerReviews: [CustomerReviewModel]
    public let smallImageURL: URL?
    public let mediumImageURL: URL?
    public let largeImageURL: URL?

    public init(
        id: String,
        name: String,
        description: String,
        city: String,
        address: String,
        pictureId: String,
        categories: [String],
        foods: [String],
        drinks: [String],
        rating: Double,
        customerReviews: [CustomerReviewModel],
        smallImageURL: URL? = nil,
        mediumImageURL: URL? = nil,
        largeImageURL: URL? = nil
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.city = city
        self.address = address
        self.pictureId = pictureId
        self.categories = categories
        self.foods = foods
        self.drinks = drinks
        self.rating = rating
        self.customerReviews = customerReviews
        self.smallImageURL = smallImageURL
        self.mediumImageURL = mediumImageURL
        self.largeImageURL = largeImageURL
    }

    public var asRestaurantModel: RestaurantModel {
        RestaurantModel(
            id: id,
            name: name,
            description: description,
            pictureId: pictureId,
            city: city,
            rating: rating,
            smallImageURL: smallImageURL,
            mediumImageURL: mediumImageURL,
            largeImageURL: largeImageURL
        )
    }
}
