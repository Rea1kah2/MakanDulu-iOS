import SwiftUI
import UIKit

public enum AppTheme {
    public enum Spacing {
        public static let xs: CGFloat = 4
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 16
        public static let xl: CGFloat = 24
    }

    public enum Radius {
        public static let sm: CGFloat = 8
        public static let md: CGFloat = 12
        public static let lg: CGFloat = 16
    }

    public static let ratingStarColor = Color(red: 0.96, green: 0.65, blue: 0.14)
    public static let cardBackground = Color(uiColor: .secondarySystemGroupedBackground)
    public static let screenBackground = Color(uiColor: .systemGroupedBackground)

    public static func formattedRating(_ rating: Double) -> String {
        String(format: "%.1f", rating)
    }
}

public enum HapticHelper {
    public static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    public static func notify(_ type: UINotificationFeedbackGenerator.FeedbackType) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
}
