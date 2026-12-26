import Alamofire
import Combine
import MakanDuluCore
@testable import RestaurantModule
import XCTest

private final class StubURLProtocol: URLProtocol {
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?

    override static func canInit(with request: URLRequest) -> Bool {
        true
    }

    override static func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        guard let handler = Self.requestHandler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}

final class RemoteDataSourceTests: XCTestCase {
    private var cancellables: Set<AnyCancellable> = []

    override func tearDown() {
        StubURLProtocol.requestHandler = nil
        cancellables.removeAll()
        super.tearDown()
    }

    private func makeSession() -> Session {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [StubURLProtocol.self]
        return Session(configuration: config)
    }

    func testGenericExecuteRequestDecodesSuccessPayload() throws {
        var capturedURL: URL?
        let json = """
        {"error":false,"message":"success","restaurants":[{"id":"1","name":"Kafe","city":"Medan","rating":4.5}]}
        """
        StubURLProtocol.requestHandler = { request in
            capturedURL = request.url
            let url = try XCTUnwrap(request.url)
            let response = try XCTUnwrap(
                HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)
            )
            return (response, Data(json.utf8))
        }

        let sut = RemoteDataSource(session: makeSession())
        let expectation = expectation(description: "Restaurants fetched")
        var items: [RestaurantItemResponse] = []

        sut.searchRestaurants(query: "Mie & Kopi")
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        XCTFail("Unexpected failure: \(error)")
                    }
                },
                receiveValue: { value in
                    items = value
                    expectation.fulfill()
                }
            )
            .store(in: &cancellables)

        wait(for: [expectation], timeout: 2.0)
        XCTAssertEqual(capturedURL?.absoluteString, "https://restaurant-api.dicoding.dev/search?q=Mie%20%26%20Kopi")
        XCTAssertEqual(items.first?.name, "Kafe")
    }

    func testGenericExecuteRequestMapsServerErrorFlag() {
        let json = """
        {"error":true,"message":"Gagal memuat data"}
        """
        StubURLProtocol.requestHandler = { request in
            let url = try XCTUnwrap(request.url)
            let response = try XCTUnwrap(
                HTTPURLResponse(url: url, statusCode: 200, httpVersion: nil, headerFields: nil)
            )
            return (response, Data(json.utf8))
        }

        let sut = RemoteDataSource(session: makeSession())
        let expectation = expectation(description: "Server error propagated")
        var caughtError: Error?

        sut.fetchRestaurants()
            .sink(
                receiveCompletion: { completion in
                    if case .failure(let error) = completion {
                        caughtError = error
                        expectation.fulfill()
                    }
                },
                receiveValue: { _ in XCTFail("Should fail when error=true") }
            )
            .store(in: &cancellables)

        wait(for: [expectation], timeout: 2.0)
        XCTAssertEqual(caughtError as? AppError, .serverError("Gagal memuat data"))
    }
}
