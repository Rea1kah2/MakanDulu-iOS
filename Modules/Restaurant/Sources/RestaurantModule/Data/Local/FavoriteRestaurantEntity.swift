import CoreData
import Foundation

@objc(FavoriteRestaurantEntity)
public final class FavoriteRestaurantEntity: NSManagedObject {
    @NSManaged public var id: String
    @NSManaged public var name: String
    @NSManaged public var restaurantDescription: String
    @NSManaged public var pictureId: String
    @NSManaged public var city: String
    @NSManaged public var rating: Double
    @NSManaged public var createdAt: Date

    @nonobjc
    public static func fetchRequest() -> NSFetchRequest<FavoriteRestaurantEntity> {
        NSFetchRequest<FavoriteRestaurantEntity>(entityName: "FavoriteRestaurantEntity")
    }
}
