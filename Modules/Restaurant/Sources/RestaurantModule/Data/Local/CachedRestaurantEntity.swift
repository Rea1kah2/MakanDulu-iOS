import CoreData
import Foundation

@objc(CachedRestaurantEntity)
public final class CachedRestaurantEntity: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var name: String
    @NSManaged public var restaurantDescription: String
    @NSManaged public var pictureId: String
    @NSManaged public var city: String
    @NSManaged public var rating: Double
    @NSManaged public var orderIndex: Int64

    @nonobjc
    public static func fetchRequest() -> NSFetchRequest<CachedRestaurantEntity> {
        NSFetchRequest<CachedRestaurantEntity>(entityName: "CachedRestaurantEntity")
    }
}
