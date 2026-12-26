import Combine
import Foundation
import MakanDuluCore

public struct UserProfileStorageDTO: Codable, Equatable {
    public let name: String
    public let role: String
    public let bio: String
    public let email: String
    public let githubURL: String
    public let linkedinURL: String
    public let photoAssetName: String

    public init(
        name: String,
        role: String,
        bio: String,
        email: String,
        githubURL: String,
        linkedinURL: String,
        photoAssetName: String
    ) {
        self.name = name
        self.role = role
        self.bio = bio
        self.email = email
        self.githubURL = githubURL
        self.linkedinURL = linkedinURL
        self.photoAssetName = photoAssetName
    }
}

public protocol ProfileLocalDataSourceProtocol {
    func observeProfile() -> AnyPublisher<UserProfileStorageDTO?, Never>
    func getProfile() -> AnyPublisher<UserProfileStorageDTO?, Never>
    func saveProfile(_ dto: UserProfileStorageDTO) -> AnyPublisher<UserProfileStorageDTO, Error>
    func resetProfile() -> AnyPublisher<Void, Never>
}

public final class ProfileLocalDataSource: ProfileLocalDataSourceProtocol {
    private static let storageKey = "com.arielafriza.makandulu.userProfile"

    private let userDefaults: UserDefaults
    private let profileSubject: CurrentValueSubject<UserProfileStorageDTO?, Never>

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.profileSubject = CurrentValueSubject(Self.loadProfile(from: userDefaults))
    }

    public func observeProfile() -> AnyPublisher<UserProfileStorageDTO?, Never> {
        profileSubject.eraseToAnyPublisher()
    }

    public func getProfile() -> AnyPublisher<UserProfileStorageDTO?, Never> {
        Just(profileSubject.value).eraseToAnyPublisher()
    }

    public func saveProfile(_ dto: UserProfileStorageDTO) -> AnyPublisher<UserProfileStorageDTO, Error> {
        Future<UserProfileStorageDTO, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.databaseError("Penyimpanan profil tidak tersedia.")))
                return
            }

            do {
                let encoded = try JSONEncoder().encode(dto)
                self.userDefaults.set(encoded, forKey: Self.storageKey)
                self.profileSubject.send(dto)
                promise(.success(dto))
            } catch {
                promise(.failure(AppError.databaseError(error.localizedDescription)))
            }
        }
        .eraseToAnyPublisher()
    }

    public func resetProfile() -> AnyPublisher<Void, Never> {
        userDefaults.removeObject(forKey: Self.storageKey)
        profileSubject.send(nil)
        return Just(()).eraseToAnyPublisher()
    }

    private static func loadProfile(from defaults: UserDefaults) -> UserProfileStorageDTO? {
        guard
            let data = defaults.data(forKey: storageKey),
            let decoded = try? JSONDecoder().decode(UserProfileStorageDTO.self, from: data),
            !decoded.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else {
            return nil
        }
        return decoded
    }
}
