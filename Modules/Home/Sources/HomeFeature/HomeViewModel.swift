import Combine
import Foundation
import MakanDuluCore
import RestaurantModule

public final class HomeViewModel: ObservableObject {
    public static let allCitiesOption = "ALL_CITIES"

    @Published public private(set) var state: ViewState<[RestaurantModel]> = .idle
    @Published public private(set) var availableCities: [String] = [HomeViewModel.allCitiesOption]
    @Published public private(set) var isFromOfflineCache = false
    @Published private var allRestaurants: [RestaurantModel] = []
    @Published public var selectedCity: String = HomeViewModel.allCitiesOption
    @Published public var selectedRatingFilter: RatingFilterOption = .all
    @Published public var sortOption: RestaurantSortOption = .recommended

    private let homeUseCase: AnyUseCase<Void, HomeFeedResult>
    private var cancellables = Set<AnyCancellable>()
    private var hasLoadedOnce = false

    public init(homeUseCase: AnyUseCase<Void, HomeFeedResult>) {
        self.homeUseCase = homeUseCase
        bindFilterPipeline()
    }

    public func loadIfNeeded() {
        guard !hasLoadedOnce else { return }
        hasLoadedOnce = true
        loadRestaurants()
    }

    public func loadRestaurants(isRefreshing: Bool = false) {
        if !isRefreshing || allRestaurants.isEmpty {
            state = .loading
        }

        homeUseCase.execute(request: nil)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion, self.allRestaurants.isEmpty {
                    self.state = .error(error.localizedDescription)
                }
            } receiveValue: { [weak self] result in
                guard let self = self else { return }
                self.isFromOfflineCache = result.isFromOfflineCache
                self.updateAvailableCities(from: result.restaurants)
                self.allRestaurants = result.restaurants
            }
            .store(in: &cancellables)
    }

    public func selectCity(_ city: String) {
        selectedCity = city
    }

    public func selectRatingFilter(_ option: RatingFilterOption) {
        selectedRatingFilter = option
    }

    public func selectSortOption(_ option: RestaurantSortOption) {
        sortOption = option
    }

    public func resetFilters() {
        selectedCity = Self.allCitiesOption
        selectedRatingFilter = .all
        sortOption = .recommended
    }

    private func bindFilterPipeline() {
        Publishers.CombineLatest4($allRestaurants, $selectedCity, $selectedRatingFilter, $sortOption)
            .dropFirst()
            .map { restaurants, city, ratingFilter, sortOption -> [RestaurantModel] in
                let cityFiltered: [RestaurantModel]
                if city == Self.allCitiesOption {
                    cityFiltered = restaurants
                } else {
                    cityFiltered = restaurants.filter { $0.city == city }
                }

                let ratingFiltered = cityFiltered.filter { $0.rating >= ratingFilter.minRating }

                switch sortOption {
                case .recommended:
                    return ratingFiltered
                case .highestRating:
                    return ratingFiltered.sorted { lhs, rhs in
                        if lhs.rating == rhs.rating {
                            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
                        }
                        return lhs.rating > rhs.rating
                    }
                case .nameAscending:
                    return ratingFiltered.sorted {
                        $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending
                    }
                }
            }
            .sink { [weak self] filtered in
                guard let self = self else { return }
                if case .loading = self.state, filtered.isEmpty, self.allRestaurants.isEmpty {
                    return
                }
                self.state = filtered.isEmpty ? .empty : .loaded(filtered)
            }
            .store(in: &cancellables)
    }

    private func updateAvailableCities(from restaurants: [RestaurantModel]) {
        let uniqueCities = Set(restaurants.map { $0.city }).sorted()
        availableCities = [Self.allCitiesOption] + uniqueCities
        if !availableCities.contains(selectedCity) {
            selectedCity = Self.allCitiesOption
        }
    }
}
