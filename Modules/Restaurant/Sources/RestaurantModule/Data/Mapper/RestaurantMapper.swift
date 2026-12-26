import Foundation
import MakanDuluCore

public struct RestaurantDomainMapper: DomainMapper {
    public typealias Source = [RestaurantItemResponse]
    public typealias Target = [RestaurantModel]

    public init() {}

    public func map(_ source: [RestaurantItemResponse]) -> [RestaurantModel] {
        RestaurantMapper.mapRestaurantResponsesToDomains(source)
    }
}

public struct RestaurantItemMapper: Mapper {
    public typealias Response = RestaurantItemResponse
    public typealias Entity = CachedRestaurantInput
    public typealias Domain = RestaurantModel

    public init() {}

    public func transformResponseToEntity(response: RestaurantItemResponse) -> CachedRestaurantInput {
        CachedRestaurantInput(
            id: response.id ?? "",
            name: response.name ?? "Tanpa Nama",
            description: RestaurantMapper.strippingHTML(response.description ?? ""),
            pictureId: response.pictureId ?? "",
            city: response.city ?? "Indonesia",
            rating: response.rating ?? 0.0
        )
    }

    public func transformEntityToDomain(entity: CachedRestaurantInput) -> RestaurantModel {
        RestaurantMapper.makeDomainModel(from: entity)
    }

    public func transformResponseToDomain(response: RestaurantItemResponse) -> RestaurantModel {
        let entity = transformResponseToEntity(response: response)
        return transformEntityToDomain(entity: entity)
    }

    public func transformDomainToEntity(domain: RestaurantModel) -> CachedRestaurantInput {
        RestaurantMapper.mapDomainToCacheInput(domain)
    }
}

public enum RestaurantMapper {
    private static let indonesianLocale = Locale(identifier: "id_ID")

    private static let inputDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = indonesianLocale
        formatter.dateFormat = "d MMMM yyyy"
        return formatter
    }()

    private static let outputDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = indonesianLocale
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter
    }()

    public static func makeDomainModel(from input: CachedRestaurantInput) -> RestaurantModel {
        RestaurantModel(
            id: input.id,
            name: input.name,
            description: input.description,
            pictureId: input.pictureId,
            city: input.city,
            rating: input.rating,
            smallImageURL: APIEndpoints.imageURL(size: .small, pictureId: input.pictureId),
            mediumImageURL: APIEndpoints.imageURL(size: .medium, pictureId: input.pictureId),
            largeImageURL: APIEndpoints.imageURL(size: .large, pictureId: input.pictureId)
        )
    }

    public static func mapRestaurantResponsesToDomains(
        _ responses: [RestaurantItemResponse]
    ) -> [RestaurantModel] {
        let itemMapper = RestaurantItemMapper()
        return responses.compactMap { response in
            guard let id = response.id, !id.isEmpty else { return nil }
            return itemMapper.transformResponseToDomain(response: response)
        }
    }

    public static func mapRestaurantDetailResponseToDomain(
        _ response: RestaurantDetailResponse
    ) -> RestaurantDetailModel {
        let categories = (response.categories ?? [])
            .compactMap { $0.name?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let foods = (response.menus?.foods ?? [])
            .compactMap { $0.name?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let drinks = (response.menus?.drinks ?? [])
            .compactMap { $0.name?.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        let pictureId = response.pictureId ?? ""
        let reviews = mapCustomerReviewResponsesToDomains(response.customerReviews ?? [])

        return RestaurantDetailModel(
            id: response.id ?? "",
            name: response.name ?? "Tanpa Nama",
            description: strippingHTML(response.description ?? ""),
            city: response.city ?? "Indonesia",
            address: response.address ?? "Alamat belum tersedia",
            pictureId: pictureId,
            categories: categories,
            foods: foods,
            drinks: drinks,
            rating: response.rating ?? 0.0,
            customerReviews: reviews,
            smallImageURL: APIEndpoints.imageURL(size: .small, pictureId: pictureId),
            mediumImageURL: APIEndpoints.imageURL(size: .medium, pictureId: pictureId),
            largeImageURL: APIEndpoints.imageURL(size: .large, pictureId: pictureId)
        )
    }

    public static func mapCustomerReviewResponsesToDomains(
        _ responses: [CustomerReviewResponse]
    ) -> [CustomerReviewModel] {
        responses.enumerated().map { index, response in
            let name = response.name ?? "Pengunjung"
            let review = strippingHTML(response.review ?? "")
            let rawDate = response.date ?? ""
            return CustomerReviewModel(
                id: "\(index)-\(name)-\(rawDate)",
                name: name,
                review: review,
                dateText: rawDate,
                formattedDate: formatReviewDate(rawDate)
            )
        }
    }

    public static func mapFavoriteEntitiesToDomains(
        _ entities: [FavoriteRestaurantEntity]
    ) -> [RestaurantModel] {
        entities.map { entity in
            makeDomainModel(
                from: CachedRestaurantInput(
                    id: entity.id,
                    name: entity.name,
                    description: entity.restaurantDescription,
                    pictureId: entity.pictureId,
                    city: entity.city,
                    rating: entity.rating
                )
            )
        }
    }

    public static func mapCachedEntitiesToDomains(
        _ entities: [CachedRestaurantEntity]
    ) -> [RestaurantModel] {
        entities.map { entity in
            makeDomainModel(
                from: CachedRestaurantInput(
                    id: entity.id,
                    name: entity.name,
                    description: entity.restaurantDescription,
                    pictureId: entity.pictureId,
                    city: entity.city,
                    rating: entity.rating
                )
            )
        }
    }

    public static func mapDomainToCacheInput(_ model: RestaurantModel) -> CachedRestaurantInput {
        CachedRestaurantInput(
            id: model.id,
            name: model.name,
            description: model.description,
            pictureId: model.pictureId,
            city: model.city,
            rating: model.rating
        )
    }

    public static func mapProfileStorageToDomain(_ dto: UserProfileStorageDTO) -> UserProfileModel {
        UserProfileModel(
            name: dto.name,
            role: dto.role,
            bio: dto.bio,
            email: dto.email,
            githubURL: dto.githubURL,
            linkedinURL: dto.linkedinURL,
            photoAssetName: dto.photoAssetName
        )
    }

    public static func mapProfileDomainToStorage(_ model: UserProfileModel) -> UserProfileStorageDTO {
        UserProfileStorageDTO(
            name: model.name,
            role: model.role,
            bio: model.bio,
            email: model.email,
            githubURL: model.githubURL,
            linkedinURL: model.linkedinURL,
            photoAssetName: model.photoAssetName
        )
    }

    public static func strippingHTML(_ text: String) -> String {
        text.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static func formatReviewDate(_ rawDate: String) -> String {
        let trimmed = rawDate.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return "-" }
        if let parsed = inputDateFormatter.date(from: trimmed) {
            return outputDateFormatter.string(from: parsed)
        }
        return trimmed
    }
}
