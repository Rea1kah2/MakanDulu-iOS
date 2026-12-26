import Combine
import Foundation
import RestaurantModule

public final class FavoriteViewModel: ObservableObject {
    @Published public private(set) var favorites: [RestaurantModel] = []
    @Published public var errorMessage: String?

    private let favoriteRepository: FavoriteRestaurantRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()

    public init(favoriteRepository: FavoriteRestaurantRepositoryProtocol) {
        self.favoriteRepository = favoriteRepository
        observeFavorites()
    }

    public func removeFavorite(id: String) {
        favoriteRepository.removeFavorite(id: id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    private func observeFavorites() {
        favoriteRepository.observeFavorites()
            .receive(on: DispatchQueue.main)
            .assign(to: &$favorites)
    }
}
