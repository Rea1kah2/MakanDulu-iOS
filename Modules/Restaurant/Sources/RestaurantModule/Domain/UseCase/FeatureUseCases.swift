import Combine
import Foundation
import MakanDuluCore

public struct SearchUseCase<Repo: Repository>: UseCase
    where Repo.Request == String, Repo.Response == [RestaurantModel] {

    private let repository: Repo

    public init(repository: Repo) {
        self.repository = repository
    }

    public func execute(request: String?) -> AnyPublisher<[RestaurantModel], Error> {
        let trimmed = (request ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return Just([])
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        return repository.execute(request: trimmed)
    }
}

public struct AddReviewUseCase<Repo: Repository>: UseCase
    where Repo.Request == AddReviewRequest, Repo.Response == [CustomerReviewModel] {

    private let repository: Repo

    public init(repository: Repo) {
        self.repository = repository
    }

    public func execute(request: AddReviewRequest?) -> AnyPublisher<[CustomerReviewModel], Error> {
        guard let request = request else {
            return Fail(error: AppError.emptyInput("Data ulasan tidak boleh kosong."))
                .eraseToAnyPublisher()
        }

        let trimmedName = request.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedReview = request.review.trimmingCharacters(in: .whitespacesAndNewlines)

        guard trimmedName.count >= 2 else {
            return Fail(error: AppError.emptyInput("Nama harus terdiri dari minimal 2 karakter."))
                .eraseToAnyPublisher()
        }

        guard trimmedReview.count >= 5 else {
            return Fail(error: AppError.emptyInput("Ulasan harus terdiri dari minimal 5 karakter."))
                .eraseToAnyPublisher()
        }

        let sanitized = AddReviewRequest(
            restaurantId: request.restaurantId,
            name: trimmedName,
            review: trimmedReview
        )
        return repository.execute(request: sanitized)
    }
}

public protocol ProfileUseCaseProtocol {
    func observeProfile() -> AnyPublisher<UserProfileModel, Never>
    func getProfile() -> AnyPublisher<UserProfileModel, Never>
    func saveProfile(_ profile: UserProfileModel) -> AnyPublisher<UserProfileModel, Error>
    func resetProfile() -> AnyPublisher<UserProfileModel, Never>
}

public final class ProfileInteractor: ProfileUseCaseProtocol {
    private let repository: ProfileRepositoryProtocol

    public init(repository: ProfileRepositoryProtocol) {
        self.repository = repository
    }

    public func observeProfile() -> AnyPublisher<UserProfileModel, Never> {
        repository.observeProfile()
    }

    public func getProfile() -> AnyPublisher<UserProfileModel, Never> {
        repository.getProfile()
    }

    public func saveProfile(_ profile: UserProfileModel) -> AnyPublisher<UserProfileModel, Error> {
        let trimmedName = profile.name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedRole = profile.role.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedEmail = profile.email.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            return Fail(error: AppError.emptyInput("Nama lengkap tidak boleh kosong."))
                .eraseToAnyPublisher()
        }

        guard !trimmedRole.isEmpty else {
            return Fail(error: AppError.emptyInput("Peran tidak boleh kosong."))
                .eraseToAnyPublisher()
        }

        guard !trimmedEmail.isEmpty, trimmedEmail.contains("@"), trimmedEmail.contains(".") else {
            return Fail(error: AppError.emptyInput("Masukkan alamat email yang valid."))
                .eraseToAnyPublisher()
        }

        let sanitized = UserProfileModel(
            name: trimmedName,
            role: trimmedRole,
            bio: profile.bio.trimmingCharacters(in: .whitespacesAndNewlines),
            email: trimmedEmail,
            githubURL: profile.githubURL.trimmingCharacters(in: .whitespacesAndNewlines),
            linkedinURL: profile.linkedinURL.trimmingCharacters(in: .whitespacesAndNewlines),
            photoAssetName: profile.photoAssetName.isEmpty
                ? UserProfileModel.defaultProfile.photoAssetName
                : profile.photoAssetName
        )

        return repository.saveProfile(sanitized)
    }

    public func resetProfile() -> AnyPublisher<UserProfileModel, Never> {
        repository.resetProfile()
    }
}
