import Foundation
import MakanDuluCore

public enum ImageSize: String {
    case small
    case medium
    case large
}

public enum APIEndpoints {
    public static let baseURL = "https://restaurant-api.dicoding.dev"

    public static func listURL() -> URL? {
        URLQueryBuilder.buildURL(baseURL: baseURL, path: "/list")
    }

    public static func detailURL(id: String) -> URL? {
        URLQueryBuilder.buildURL(baseURL: baseURL, path: "/detail/\(id)")
    }

    public static func searchURL(query: String) -> URL? {
        URLQueryBuilder.buildURL(
            baseURL: baseURL,
            path: "/search",
            queryItems: [URLQueryItem(name: "q", value: query)]
        )
    }

    public static func addReviewURL() -> URL? {
        URLQueryBuilder.buildURL(baseURL: baseURL, path: "/review")
    }

    public static func imageURL(size: ImageSize, pictureId: String) -> URL? {
        let trimmed = pictureId.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        return URLQueryBuilder.buildURL(
            baseURL: baseURL,
            path: "/images/\(size.rawValue)/\(trimmed)"
        )
    }
}
