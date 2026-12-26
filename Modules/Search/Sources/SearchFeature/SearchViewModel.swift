import Combine
import Foundation
import MakanDuluCore
import RestaurantModule

public final class SearchViewModel<S: Scheduler>: ObservableObject {
    @Published public var query = ""
    @Published public private(set) var state: ViewState<[RestaurantModel]> = .idle
    @Published public private(set) var activeQuery = ""
    @Published public private(set) var recentSearches: [String] = []

    public let suggestions: [String] = ["Kafe", "Medan", "Italia", "Kopi"]

    private let searchUseCase: AnyUseCase<String, [RestaurantModel]>
    private let recentSearchRepository: RecentSearchRepositoryProtocol
    private let scheduler: S
    private let debounceInterval: S.SchedulerTimeType.Stride
    private let retryTrigger = PassthroughSubject<Void, Never>()
    private var cancellables = Set<AnyCancellable>()

    public init(
        searchUseCase: AnyUseCase<String, [RestaurantModel]>,
        recentSearchRepository: RecentSearchRepositoryProtocol,
        scheduler: S,
        debounceInterval: S.SchedulerTimeType.Stride
    ) {
        self.searchUseCase = searchUseCase
        self.recentSearchRepository = recentSearchRepository
        self.scheduler = scheduler
        self.debounceInterval = debounceInterval
        bindRecentSearches()
        bindSearchPipeline()
    }

    public func applySuggestion(_ keyword: String) {
        query = keyword
    }

    public func clearSearch() {
        query = ""
        activeQuery = ""
        state = .idle
    }

    public func retryLastSearch() {
        retryTrigger.send(())
    }

    public func removeRecentSearch(_ item: String) {
        recentSearchRepository.removeSearch(item)
    }

    public func clearRecentSearches() {
        recentSearchRepository.clearAll()
    }

    private func bindRecentSearches() {
        recentSearchRepository.observeRecentSearches()
            .receive(on: scheduler)
            .assign(to: &$recentSearches)
    }

    private func bindSearchPipeline() {
        let typedQueries = $query
            .dropFirst()
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .debounce(for: debounceInterval, scheduler: scheduler)
            .removeDuplicates()

        let retryQueries = retryTrigger
            .compactMap { [weak self] _ -> String? in
                self?.query.trimmingCharacters(in: .whitespacesAndNewlines)
            }

        Publishers.Merge(typedQueries, retryQueries)
            .map { [weak self] trimmed -> AnyPublisher<ViewState<[RestaurantModel]>, Never> in
                guard let self = self else {
                    return Just(.idle).eraseToAnyPublisher()
                }
                self.activeQuery = trimmed
                guard !trimmed.isEmpty else {
                    return Just(.idle).eraseToAnyPublisher()
                }
                self.state = .loading
                return self.searchUseCase.execute(request: trimmed)
                    .handleEvents(receiveOutput: { [weak self] results in
                        if !results.isEmpty {
                            self?.recentSearchRepository.addSearch(trimmed)
                        }
                    })
                    .map { restaurants -> ViewState<[RestaurantModel]> in
                        restaurants.isEmpty ? .empty : .loaded(restaurants)
                    }
                    .catch { error -> Just<ViewState<[RestaurantModel]>> in
                        Just(.error(error.localizedDescription))
                    }
                    .eraseToAnyPublisher()
            }
            .switchToLatest()
            .receive(on: scheduler)
            .sink { [weak self] newState in
                self?.state = newState
            }
            .store(in: &cancellables)
    }
}

public extension SearchViewModel where S == DispatchQueue {
    convenience init(
        searchUseCase: AnyUseCase<String, [RestaurantModel]>,
        recentSearchRepository: RecentSearchRepositoryProtocol
    ) {
        self.init(
            searchUseCase: searchUseCase,
            recentSearchRepository: recentSearchRepository,
            scheduler: .main,
            debounceInterval: .milliseconds(450)
        )
    }
}
