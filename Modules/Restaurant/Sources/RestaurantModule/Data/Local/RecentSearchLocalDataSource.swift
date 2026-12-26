import Combine
import Foundation

public protocol RecentSearchLocalDataSourceProtocol {
    func observeRecentSearches() -> AnyPublisher<[String], Never>
    func addSearch(_ query: String)
    func removeSearch(_ query: String)
    func clearAll()
}

public final class RecentSearchLocalDataSource: RecentSearchLocalDataSourceProtocol {
    private static let storageKey = "com.arielafriza.makandulu.recentSearches"
    private let maxCount: Int
    private let userDefaults: UserDefaults
    private let subject: CurrentValueSubject<[String], Never>

    public init(userDefaults: UserDefaults = .standard, maxCount: Int = 6) {
        self.userDefaults = userDefaults
        self.maxCount = maxCount
        let stored = userDefaults.stringArray(forKey: Self.storageKey) ?? []
        self.subject = CurrentValueSubject(Array(stored.prefix(maxCount)))
    }

    public func observeRecentSearches() -> AnyPublisher<[String], Never> {
        subject.eraseToAnyPublisher()
    }

    public func addSearch(_ query: String) {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        var updated = subject.value.filter {
            $0.caseInsensitiveCompare(trimmed) != .orderedSame
        }
        updated.insert(trimmed, at: 0)
        if updated.count > maxCount {
            updated = Array(updated.prefix(maxCount))
        }
        persist(updated)
    }

    public func removeSearch(_ query: String) {
        let updated = subject.value.filter {
            $0.caseInsensitiveCompare(query) != .orderedSame
        }
        persist(updated)
    }

    public func clearAll() {
        persist([])
    }

    private func persist(_ items: [String]) {
        userDefaults.set(items, forKey: Self.storageKey)
        subject.send(items)
    }
}
