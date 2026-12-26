import Kingfisher
import SwiftUI

public struct RestaurantRowDisplayData: Equatable {
    public let name: String
    public let city: String
    public let description: String
    public let rating: Double
    public let imageURL: URL?

    public init(
        name: String,
        city: String,
        description: String,
        rating: Double,
        imageURL: URL?
    ) {
        self.name = name
        self.city = city
        self.description = description
        self.rating = rating
        self.imageURL = imageURL
    }
}

public struct RestaurantCardRow: View {
    private let item: RestaurantRowDisplayData

    public init(item: RestaurantRowDisplayData) {
        self.item = item
    }

    public var body: some View {
        HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
            thumbnail

            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: AppTheme.Spacing.sm) {
                    Text(item.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .lineLimit(1)

                    Spacer(minLength: AppTheme.Spacing.xs)

                    RatingBadge(rating: item.rating)
                }

                Label(item.city, systemImage: "mappin.and.ellipse")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.secondary)
                    .lineLimit(1)

                Text(item.description)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "\(item.name), \(item.city), rating \(AppTheme.formattedRating(item.rating))"
        )
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let url = item.imageURL {
            KFImage(url)
                .placeholder {
                    ZStack {
                        Color(uiColor: .tertiarySystemFill)
                        ProgressView()
                            .tint(.accentColor)
                    }
                    .shimmering()
                }
                .onFailureImage(nil)
                .fade(duration: 0.2)
                .resizable()
                .scaledToFill()
                .frame(width: 88, height: 88)
                .background(Color(uiColor: .tertiarySystemFill))
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
                .accessibilityHidden(true)
        } else {
            ZStack {
                Color(uiColor: .tertiarySystemFill)
                Image(systemName: "fork.knife")
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            .frame(width: 88, height: 88)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
            .accessibilityHidden(true)
        }
    }
}

public struct RatingBadge: View {
    @EnvironmentObject private var languageManager: LanguageManager
    private let rating: Double

    public init(rating: Double) {
        self.rating = rating
    }

    public var body: some View {
        let formatted = AppTheme.formattedRating(rating)
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .font(.caption2.weight(.bold))
                .foregroundColor(AppTheme.ratingStarColor)

            Text(formatted)
                .font(.caption.weight(.bold))
                .foregroundColor(.primary)
                .monospacedDigit()
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(AppTheme.ratingStarColor.opacity(0.14))
        .clipShape(Capsule())
        .accessibilityElement(children: .combine)
        .accessibilityLabel(languageManager.localizedFormat("common.rating.accessibility", formatted))
    }
}
