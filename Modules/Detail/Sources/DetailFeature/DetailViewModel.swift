import Combine
import Foundation
import MakanDuluCore
import RestaurantModule

public final class DetailViewModel: ObservableObject {
    public let restaurantId: String

    @Published public private(set) var state: ViewState<RestaurantDetailModel> = .idle
    @Published public private(set) var isFavorite = false
    @Published public private(set) var isSubmittingReview = false
    @Published public var reviewerName = ""
    @Published public var reviewText = ""
    @Published public var reviewErrorMessage: String?
    @Published public var showAddReviewSheet = false
    @Published public var favoriteErrorMessage: String?

    private let detailUseCase: AnyUseCase<String, RestaurantDetailModel>
    private let addReviewUseCase: AnyUseCase<AddReviewRequest, [CustomerReviewModel]>
    private let favoriteRepository: FavoriteRestaurantRepositoryProtocol
    private let profileRepository: ProfileRepositoryProtocol
    private var cancellables = Set<AnyCancellable>()
    private var currentDetail: RestaurantDetailModel?
    private var hasLoadedOnce = false

    public var isReviewFormValid: Bool {
        reviewerName.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2
            && reviewText.trimmingCharacters(in: .whitespacesAndNewlines).count >= 5
    }

    public init(
        restaurantId: String,
        detailUseCase: AnyUseCase<String, RestaurantDetailModel>,
        addReviewUseCase: AnyUseCase<AddReviewRequest, [CustomerReviewModel]>,
        favoriteRepository: FavoriteRestaurantRepositoryProtocol,
        profileRepository: ProfileRepositoryProtocol
    ) {
        self.restaurantId = restaurantId
        self.detailUseCase = detailUseCase
        self.addReviewUseCase = addReviewUseCase
        self.favoriteRepository = favoriteRepository
        self.profileRepository = profileRepository
        bindFavoriteState()
        loadDefaultReviewerName()
    }

    public func loadIfNeeded() {
        guard !hasLoadedOnce else { return }
        hasLoadedOnce = true
        loadDetail()
    }

    public func loadDetail() {
        state = .loading
        detailUseCase.execute(request: restaurantId)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                if case .failure(let error) = completion {
                    self.state = .error(error.localizedDescription)
                }
            } receiveValue: { [weak self] detail in
                guard let self = self else { return }
                self.currentDetail = detail
                self.state = .loaded(detail)
            }
            .store(in: &cancellables)
    }

    public func toggleFavorite() {
        guard let detail = currentDetail else { return }
        favoriteErrorMessage = nil
        favoriteRepository.toggleFavorite(restaurant: detail.asRestaurantModel)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.favoriteErrorMessage = error.localizedDescription
                }
            } receiveValue: { _ in }
            .store(in: &cancellables)
    }

    public func presentAddReviewSheet() {
        reviewErrorMessage = nil
        if reviewerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            loadDefaultReviewerName()
        }
        showAddReviewSheet = true
    }

    public func submitReview() {
        reviewErrorMessage = nil
        isSubmittingReview = true

        let request = AddReviewRequest(
            restaurantId: restaurantId,
            name: reviewerName,
            review: reviewText
        )

        addReviewUseCase.execute(request: request)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                guard let self = self else { return }
                self.isSubmittingReview = false
                if case .failure(let error) = completion {
                    self.reviewErrorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updatedReviews in
                guard let self = self else { return }
                if let existing = self.currentDetail {
                    let updated = RestaurantDetailModel(
                        id: existing.id,
                        name: existing.name,
                        description: existing.description,
                        city: existing.city,
                        address: existing.address,
                        pictureId: existing.pictureId,
                        categories: existing.categories,
                        foods: existing.foods,
                        drinks: existing.drinks,
                        rating: existing.rating,
                        customerReviews: updatedReviews,
                        smallImageURL: existing.smallImageURL,
                        mediumImageURL: existing.mediumImageURL,
                        largeImageURL: existing.largeImageURL
                    )
                    self.currentDetail = updated
                    self.state = .loaded(updated)
                }
                self.reviewText = ""
                self.showAddReviewSheet = false
            }
            .store(in: &cancellables)
    }

    public func shareMessage(for detail: RestaurantDetailModel, template: String) -> String {
        let ratingText = String(format: "%.1f", detail.rating)
        return String(format: template, detail.name, detail.city, ratingText, detail.address)
    }

    private func bindFavoriteState() {
        favoriteRepository.isFavorite(id: restaurantId)
            .receive(on: DispatchQueue.main)
            .assign(to: &$isFavorite)
    }

    private func loadDefaultReviewerName() {
        profileRepository.getProfile()
            .map { $0.name }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] name in
                guard let self = self else { return }
                if self.reviewerName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    self.reviewerName = name
                }
            }
            .store(in: &cancellables)
    }
}
