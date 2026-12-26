@testable import AboutFeature
import Combine
import MakanDuluCore
import RestaurantModule
import XCTest

private final class StubProfileUseCase: ProfileUseCaseProtocol {
    let subject = CurrentValueSubject<UserProfileModel, Never>(.defaultProfile)

    func observeProfile() -> AnyPublisher<UserProfileModel, Never> { subject.eraseToAnyPublisher() }
    func getProfile() -> AnyPublisher<UserProfileModel, Never> { Just(subject.value).eraseToAnyPublisher() }
    func saveProfile(_ profile: UserProfileModel) -> AnyPublisher<UserProfileModel, Error> {
        guard !profile.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return Fail(error: AppError.emptyInput("Empty")).eraseToAnyPublisher()
        }
        subject.send(profile)
        return Just(profile).setFailureType(to: Error.self).eraseToAnyPublisher()
    }
    func resetProfile() -> AnyPublisher<UserProfileModel, Never> {
        subject.send(.defaultProfile)
        return Just(.defaultProfile).eraseToAnyPublisher()
    }
}

final class AboutFeatureTests: XCTestCase {
    private var cancellables: Set<AnyCancellable> = []

    override func tearDown() {
        cancellables.removeAll()
        super.tearDown()
    }

    func testSavesAndResetsProfile() {
        let useCase = StubProfileUseCase()
        let viewModel = AboutViewModel(profileUseCase: useCase)

        viewModel.prepareEditDraft()
        viewModel.draftName = "Ariel V2"
        viewModel.draftEmail = "ariel@example.com"

        let savedExp = expectation(description: "Saved profile")
        viewModel.$profile
            .dropFirst()
            .first { $0.name == "Ariel V2" }
            .sink { _ in savedExp.fulfill() }
            .store(in: &cancellables)
        viewModel.saveProfile()
        wait(for: [savedExp], timeout: 2.0)

        let resetExp = expectation(description: "Reset profile")
        viewModel.$profile
            .dropFirst()
            .first { $0 == .defaultProfile }
            .sink { _ in resetExp.fulfill() }
            .store(in: &cancellables)
        viewModel.resetToDefault()
        wait(for: [resetExp], timeout: 2.0)
        XCTAssertEqual(viewModel.profile, .defaultProfile)
    }

    func testAboutViewModelDeallocatesWithoutRetainCycle() {
        weak var weakVM: AboutViewModel?
        let useCase = StubProfileUseCase()

        autoreleasepool {
            let vm = AboutViewModel(profileUseCase: useCase)
            weakVM = vm
            XCTAssertNotNil(weakVM)
        }

        XCTAssertNil(weakVM)
    }
}
