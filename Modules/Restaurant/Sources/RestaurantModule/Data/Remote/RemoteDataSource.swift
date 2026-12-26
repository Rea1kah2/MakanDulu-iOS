import Alamofire
import Combine
import Foundation
import MakanDuluCore

public protocol RemoteDataSourceProtocol {
    func fetchRestaurants() -> AnyPublisher<[RestaurantItemResponse], Error>
    func searchRestaurants(query: String) -> AnyPublisher<[RestaurantItemResponse], Error>
    func fetchRestaurantDetail(id: String) -> AnyPublisher<RestaurantDetailResponse, Error>
    func addReview(request: AddReviewRequest) -> AnyPublisher<[CustomerReviewResponse], Error>
}

public final class RemoteDataSource: RemoteDataSourceProtocol {
    private let session: Session

    public init(session: Session = .default) {
        self.session = session
    }

    public func fetchRestaurants() -> AnyPublisher<[RestaurantItemResponse], Error> {
        executeRequest(
            url: APIEndpoints.listURL(),
            responseType: RestaurantListResponse.self,
            extract: { $0.restaurants ?? [] }
        )
    }

    public func searchRestaurants(query: String) -> AnyPublisher<[RestaurantItemResponse], Error> {
        executeRequest(
            url: APIEndpoints.searchURL(query: query),
            responseType: RestaurantListResponse.self,
            extract: { $0.restaurants ?? [] }
        )
    }

    public func fetchRestaurantDetail(id: String) -> AnyPublisher<RestaurantDetailResponse, Error> {
        executeRequest(
            url: APIEndpoints.detailURL(id: id),
            responseType: RestaurantDetailWrapperResponse.self,
            extract: { payload in
                guard let detail = payload.restaurant else {
                    throw AppError.serverError("Detail restoran tidak ditemukan.")
                }
                return detail
            }
        )
    }

    public func addReview(request: AddReviewRequest) -> AnyPublisher<[CustomerReviewResponse], Error> {
        let parameters: [String: String] = [
            "id": request.restaurantId,
            "name": request.name,
            "review": request.review
        ]
        return executeRequest(
            url: APIEndpoints.addReviewURL(),
            method: .post,
            parameters: parameters,
            encoding: JSONEncoding.default,
            responseType: AddReviewResponse.self,
            extract: { $0.customerReviews ?? [] }
        )
    }

    private func executeRequest<Response: Decodable & APIResponseProtocol, Output>(
        url: URL?,
        method: HTTPMethod = .get,
        parameters: Parameters? = nil,
        encoding: ParameterEncoding = URLEncoding.default,
        responseType: Response.Type,
        extract: @escaping (Response) throws -> Output
    ) -> AnyPublisher<Output, Error> {
        guard let url = url else {
            return Fail(error: AppError.invalidURL).eraseToAnyPublisher()
        }

        return session.request(
            url,
            method: method,
            parameters: parameters,
            encoding: encoding
        )
        .validate()
        .publishDecodable(type: responseType)
        .tryMap { [weak self] response -> Output in
            if let afError = response.error {
                throw self?.mapAFError(afError) ?? AppError.networkUnavailable
            }
            guard let payload = response.value else {
                throw AppError.decodingFailed
            }
            if payload.error == true {
                throw AppError.serverError(payload.message ?? "")
            }
            return try extract(payload)
        }
        .eraseToAnyPublisher()
    }

    private func mapAFError(_ error: AFError) -> AppError {
        if let urlError = error.underlyingError as? URLError {
            switch urlError.code {
            case .notConnectedToInternet, .networkConnectionLost, .timedOut, .cannotFindHost, .cannotConnectToHost:
                return .networkUnavailable
            default:
                break
            }
        }
        if case .responseSerializationFailed = error {
            return .decodingFailed
        }
        if let statusCode = error.responseCode {
            return .serverError("Server mengembalikan kode \(statusCode).")
        }
        return .networkUnavailable
    }
}

public struct FetchRestaurantsDataSource: DataSource {
    public typealias Request = Void
    public typealias Response = [RestaurantItemResponse]

    private let remote: RemoteDataSourceProtocol

    public init(remote: RemoteDataSourceProtocol) {
        self.remote = remote
    }

    public func execute(request: Void?) -> AnyPublisher<[RestaurantItemResponse], Error> {
        remote.fetchRestaurants()
    }
}

public struct SearchRestaurantsDataSource: DataSource {
    public typealias Request = String
    public typealias Response = [RestaurantItemResponse]

    private let remote: RemoteDataSourceProtocol

    public init(remote: RemoteDataSourceProtocol) {
        self.remote = remote
    }

    public func execute(request: String?) -> AnyPublisher<[RestaurantItemResponse], Error> {
        remote.searchRestaurants(query: request ?? "")
    }
}

public struct FetchRestaurantDetailDataSource: DataSource {
    public typealias Request = String
    public typealias Response = RestaurantDetailResponse

    private let remote: RemoteDataSourceProtocol

    public init(remote: RemoteDataSourceProtocol) {
        self.remote = remote
    }

    public func execute(request: String?) -> AnyPublisher<RestaurantDetailResponse, Error> {
        remote.fetchRestaurantDetail(id: request ?? "")
    }
}

public struct AddReviewDataSource: DataSource {
    public typealias Request = AddReviewRequest
    public typealias Response = [CustomerReviewResponse]

    private let remote: RemoteDataSourceProtocol

    public init(remote: RemoteDataSourceProtocol) {
        self.remote = remote
    }

    public func execute(request: AddReviewRequest?) -> AnyPublisher<[CustomerReviewResponse], Error> {
        guard let request = request else {
            return Fail(error: AppError.emptyInput("Data ulasan tidak boleh kosong.")).eraseToAnyPublisher()
        }
        return remote.addReview(request: request)
    }
}
