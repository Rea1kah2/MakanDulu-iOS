import Combine
import Foundation
import RestaurantModule

public final class AboutViewModel: ObservableObject {
    @Published public private(set) var profile: UserProfileModel = .defaultProfile
    @Published public var draftName = ""
    @Published public var draftRole = ""
    @Published public var draftBio = ""
    @Published public var draftEmail = ""
    @Published public var draftGithubURL = ""
    @Published public var draftLinkedinURL = ""
    @Published public var validationError: String?
    @Published public var showEditSheet = false

    private let profileUseCase: ProfileUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()

    public var isDraftValid: Bool {
        let email = draftEmail.trimmingCharacters(in: .whitespacesAndNewlines)
        return !draftName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !draftRole.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && email.contains("@")
            && email.contains(".")
    }

    public init(profileUseCase: ProfileUseCaseProtocol) {
        self.profileUseCase = profileUseCase
        observeProfile()
    }

    public func prepareEditDraft() {
        validationError = nil
        draftName = profile.name
        draftRole = profile.role
        draftBio = profile.bio
        draftEmail = profile.email
        draftGithubURL = profile.githubURL
        draftLinkedinURL = profile.linkedinURL
        showEditSheet = true
    }

    public func saveProfile() {
        validationError = nil
        let updated = UserProfileModel(
            name: draftName,
            role: draftRole,
            bio: draftBio,
            email: draftEmail,
            githubURL: draftGithubURL,
            linkedinURL: draftLinkedinURL,
            photoAssetName: profile.photoAssetName
        )

        profileUseCase.saveProfile(updated)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case .failure(let error) = completion {
                    self?.validationError = error.localizedDescription
                }
            } receiveValue: { [weak self] _ in
                self?.showEditSheet = false
            }
            .store(in: &cancellables)
    }

    public func resetToDefault() {
        validationError = nil
        profileUseCase.resetProfile()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.showEditSheet = false
            }
            .store(in: &cancellables)
    }

    private func observeProfile() {
        profileUseCase.observeProfile()
            .receive(on: DispatchQueue.main)
            .assign(to: &$profile)
    }
}
