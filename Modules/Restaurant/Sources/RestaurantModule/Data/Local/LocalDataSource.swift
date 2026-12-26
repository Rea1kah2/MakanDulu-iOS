import Combine
import CoreData
import Foundation
import MakanDuluCore

public struct CachedRestaurantInput: Equatable {
    public let id: String
    public let name: String
    public let description: String
    public let pictureId: String
    public let city: String
    public let rating: Double

    public init(
        id: String,
        name: String,
        description: String,
        pictureId: String,
        city: String,
        rating: Double
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.pictureId = pictureId
        self.city = city
        self.rating = rating
    }
}

public protocol LocalDataSourceProtocol {
    func observeFavorites() -> AnyPublisher<[FavoriteRestaurantEntity], Never>
    func isFavorite(id: String) -> AnyPublisher<Bool, Never>
    func toggleFavorite(input: CachedRestaurantInput) -> AnyPublisher<Bool, Error>
    func removeFavorite(id: String) -> AnyPublisher<Void, Error>
    func getCachedRestaurants() -> AnyPublisher<[CachedRestaurantEntity], Error>
    func replaceCachedRestaurants(_ items: [CachedRestaurantInput]) -> AnyPublisher<Void, Error>
}

public final class LocalDataSource: LocalDataSourceProtocol {
    private let context: NSManagedObjectContext
    private let favoritesSubject = CurrentValueSubject<[FavoriteRestaurantEntity], Never>([])

    public init(stack: CoreDataStack) {
        self.context = stack.viewContext
        reloadFavoritesSnapshot()
    }

    public func observeFavorites() -> AnyPublisher<[FavoriteRestaurantEntity], Never> {
        favoritesSubject.eraseToAnyPublisher()
    }

    public func isFavorite(id: String) -> AnyPublisher<Bool, Never> {
        favoritesSubject
            .map { entities in entities.contains { $0.id == id } }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    public func toggleFavorite(input: CachedRestaurantInput) -> AnyPublisher<Bool, Error> {
        Future<Bool, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.databaseError("Penyimpanan lokal tidak tersedia.")))
                return
            }

            self.context.perform {
                do {
                    let request = FavoriteRestaurantEntity.fetchRequest()
                    request.predicate = NSPredicate(format: "id == %@", input.id)
                    let existing = try self.context.fetch(request)

                    let isNowFavorite: Bool
                    if !existing.isEmpty {
                        existing.forEach { self.context.delete($0) }
                        isNowFavorite = false
                    } else {
                        let entity = FavoriteRestaurantEntity(context: self.context)
                        entity.id = input.id
                        entity.name = input.name
                        entity.restaurantDescription = input.description
                        entity.pictureId = input.pictureId
                        entity.city = input.city
                        entity.rating = input.rating
                        entity.createdAt = Date()
                        isNowFavorite = true
                    }

                    try self.context.save()
                    self.emitLatestFavoritesOnCurrentThread()
                    promise(.success(isNowFavorite))
                } catch {
                    self.context.rollback()
                    promise(.failure(AppError.databaseError(error.localizedDescription)))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    public func removeFavorite(id: String) -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.databaseError("Penyimpanan lokal tidak tersedia.")))
                return
            }

            self.context.perform {
                do {
                    let request = FavoriteRestaurantEntity.fetchRequest()
                    request.predicate = NSPredicate(format: "id == %@", id)
                    let existing = try self.context.fetch(request)
                    existing.forEach { self.context.delete($0) }

                    if self.context.hasChanges {
                        try self.context.save()
                    }
                    self.emitLatestFavoritesOnCurrentThread()
                    promise(.success(()))
                } catch {
                    self.context.rollback()
                    promise(.failure(AppError.databaseError(error.localizedDescription)))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    public func getCachedRestaurants() -> AnyPublisher<[CachedRestaurantEntity], Error> {
        Future<[CachedRestaurantEntity], Error> { [weak self] promise in
            guard let self = self else {
                promise(.success([]))
                return
            }

            self.context.perform {
                do {
                    let request = CachedRestaurantEntity.fetchRequest()
                    request.sortDescriptors = [NSSortDescriptor(key: "orderIndex", ascending: true)]
                    let cached = try self.context.fetch(request)
                    promise(.success(cached))
                } catch {
                    promise(.failure(AppError.databaseError(error.localizedDescription)))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    public func replaceCachedRestaurants(_ items: [CachedRestaurantInput]) -> AnyPublisher<Void, Error> {
        Future<Void, Error> { [weak self] promise in
            guard let self = self else {
                promise(.failure(AppError.databaseError("Penyimpanan lokal tidak tersedia.")))
                return
            }

            self.context.perform {
                do {
                    let request = CachedRestaurantEntity.fetchRequest()
                    let oldEntities = try self.context.fetch(request)
                    oldEntities.forEach { self.context.delete($0) }

                    for (index, item) in items.enumerated() {
                        let entity = CachedRestaurantEntity(context: self.context)
                        entity.id = item.id
                        entity.name = item.name
                        entity.restaurantDescription = item.description
                        entity.pictureId = item.pictureId
                        entity.city = item.city
                        entity.rating = item.rating
                        entity.orderIndex = Int64(index)
                    }

                    if self.context.hasChanges {
                        try self.context.save()
                    }
                    promise(.success(()))
                } catch {
                    self.context.rollback()
                    promise(.failure(AppError.databaseError(error.localizedDescription)))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    private func reloadFavoritesSnapshot() {
        context.performAndWait {
            emitLatestFavoritesOnCurrentThread()
        }
    }

    private func emitLatestFavoritesOnCurrentThread() {
        let request = FavoriteRestaurantEntity.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        let entities = (try? context.fetch(request)) ?? []
        favoritesSubject.send(entities)
    }
}
