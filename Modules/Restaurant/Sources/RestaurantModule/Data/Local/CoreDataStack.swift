import CoreData
import Foundation

public final class CoreDataStack {
    public static let sharedModel: NSManagedObjectModel = makeManagedObjectModel()

    public let persistentContainer: NSPersistentContainer

    public var viewContext: NSManagedObjectContext {
        persistentContainer.viewContext
    }

    public init(inMemory: Bool = false) {
        persistentContainer = NSPersistentContainer(
            name: "MakanDuluModel",
            managedObjectModel: Self.sharedModel
        )

        if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            description.url = URL(fileURLWithPath: "/dev/null")
            persistentContainer.persistentStoreDescriptions = [description]
        }

        persistentContainer.loadPersistentStores { _, error in
            if let error = error {
                assertionFailure("Core Data gagal dimuat: \(error.localizedDescription)")
            }
        }

        persistentContainer.viewContext.automaticallyMergesChangesFromParent = true
        persistentContainer.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    private static func makeManagedObjectModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()
        model.entities = [
            makeFavoriteEntity(),
            makeCachedEntity()
        ]
        return model
    }

    private static func makeFavoriteEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "FavoriteRestaurantEntity"
        entity.managedObjectClassName = NSStringFromClass(FavoriteRestaurantEntity.self)
        entity.properties = [
            makeStringAttribute(name: "id"),
            makeStringAttribute(name: "name"),
            makeStringAttribute(name: "restaurantDescription"),
            makeStringAttribute(name: "pictureId"),
            makeStringAttribute(name: "city"),
            makeDoubleAttribute(name: "rating"),
            makeDateAttribute(name: "createdAt")
        ]
        return entity
    }

    private static func makeCachedEntity() -> NSEntityDescription {
        let entity = NSEntityDescription()
        entity.name = "CachedRestaurantEntity"
        entity.managedObjectClassName = NSStringFromClass(CachedRestaurantEntity.self)
        entity.properties = [
            makeStringAttribute(name: "id"),
            makeStringAttribute(name: "name"),
            makeStringAttribute(name: "restaurantDescription"),
            makeStringAttribute(name: "pictureId"),
            makeStringAttribute(name: "city"),
            makeDoubleAttribute(name: "rating"),
            makeInt64Attribute(name: "orderIndex")
        ]
        return entity
    }

    private static func makeStringAttribute(name: String) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = .stringAttributeType
        attribute.isOptional = false
        attribute.defaultValue = ""
        return attribute
    }

    private static func makeDoubleAttribute(name: String) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = .doubleAttributeType
        attribute.isOptional = false
        attribute.defaultValue = 0.0
        return attribute
    }

    private static func makeDateAttribute(name: String) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = .dateAttributeType
        attribute.isOptional = false
        attribute.defaultValue = Date()
        return attribute
    }

    private static func makeInt64Attribute(name: String) -> NSAttributeDescription {
        let attribute = NSAttributeDescription()
        attribute.name = name
        attribute.attributeType = .integer64AttributeType
        attribute.isOptional = false
        attribute.defaultValue = 0
        return attribute
    }
}
