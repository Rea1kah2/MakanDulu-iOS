import Foundation
import MakanDuluCore

public enum AppLanguage: String, CaseIterable, Identifiable {
    case indonesian = "id"
    case english = "en"

    public var id: String { rawValue }

    public var displayNameKey: String {
        switch self {
        case .indonesian:
            return "about.language.indonesian"
        case .english:
            return "about.language.english"
        }
    }
}

public final class LanguageManager: ObservableObject {
    private static let storageKey = "com.arielafriza.makandulu.appLanguage"

    private let userDefaults: UserDefaults

    @Published public var language: AppLanguage {
        didSet {
            userDefaults.set(language.rawValue, forKey: Self.storageKey)
        }
    }

    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        if let saved = userDefaults.string(forKey: Self.storageKey),
           let parsed = AppLanguage(rawValue: saved) {
            self.language = parsed
        } else {
            self.language = .indonesian
        }
    }

    public func setLanguage(_ newLanguage: AppLanguage) {
        guard language != newLanguage else { return }
        language = newLanguage
    }

    public func localized(_ key: String) -> String {
        localized(key, language: language)
    }

    public func localized(_ key: String, language targetLanguage: AppLanguage) -> String {
        guard let path = Bundle.module.path(forResource: targetLanguage.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return NSLocalizedString(key, bundle: .module, comment: "")
        }
        return NSLocalizedString(key, bundle: bundle, comment: "")
    }

    public func localizedFormat(_ key: String, _ arguments: CVarArg...) -> String {
        String(format: localized(key), arguments: arguments)
    }

    public func localizedError(_ error: Error) -> String {
        if let appError = error as? AppError {
            switch appError {
            case .serverError(let message) where !message.isEmpty:
                return message
            case .emptyInput(let message) where !message.isEmpty:
                return message
            case .databaseError(let message) where !message.isEmpty:
                return message
            default:
                return localized(appError.localizationKey)
            }
        }
        return error.localizedDescription
    }
}
