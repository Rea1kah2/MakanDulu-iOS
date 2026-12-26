import SwiftUI

public struct LoadingSkeletonListView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    private let rowCount: Int

    public init(rowCount: Int = 6) {
        self.rowCount = rowCount
    }

    public var body: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            ForEach(0..<rowCount, id: \.self) { _ in
                HStack(spacing: AppTheme.Spacing.md) {
                    RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous)
                        .fill(Color(uiColor: .tertiarySystemFill))
                        .frame(width: 88, height: 88)

                    VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color(uiColor: .tertiarySystemFill))
                            .frame(height: 16)
                            .padding(.trailing, 48)

                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color(uiColor: .tertiarySystemFill))
                            .frame(width: 110, height: 12)

                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color(uiColor: .tertiarySystemFill))
                            .frame(height: 11)

                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(Color(uiColor: .tertiarySystemFill))
                            .frame(height: 11)
                            .padding(.trailing, 32)
                    }
                }
                .padding(AppTheme.Spacing.md)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
                .shimmering()
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(languageManager.localized("common.loading.restaurants"))
    }
}

public struct ErrorStateView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    private let title: String?
    private let message: String
    private let retryTitle: String?
    private let onRetry: () -> Void

    public init(
        title: String? = nil,
        message: String,
        retryTitle: String? = nil,
        onRetry: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.retryTitle = retryTitle
        self.onRetry = onRetry
    }

    public var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 44, weight: .semibold))
                .foregroundColor(.accentColor)
                .accessibilityHidden(true)

            VStack(spacing: AppTheme.Spacing.xs) {
                Text(title ?? languageManager.localized("common.error.title"))
                    .font(.headline)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: onRetry) {
                Label(retryTitle ?? languageManager.localized("common.retry"), systemImage: "arrow.clockwise")
                    .font(.body.weight(.semibold))
                    .frame(minHeight: 44)
                    .padding(.horizontal, AppTheme.Spacing.lg)
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(AppTheme.Spacing.xl)
        .frame(maxWidth: .infinity)
    }
}

public struct EmptyStateView: View {
    private let systemImage: String
    private let title: String
    private let message: String
    private let actionTitle: String?
    private let onAction: (() -> Void)?

    public init(
        systemImage: String,
        title: String,
        message: String,
        actionTitle: String? = nil,
        onAction: (() -> Void)? = nil
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.onAction = onAction
    }

    public var body: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: systemImage)
                .font(.system(size: 44, weight: .semibold))
                .foregroundColor(.secondary)
                .accessibilityHidden(true)

            VStack(spacing: AppTheme.Spacing.xs) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let actionTitle = actionTitle, let onAction = onAction {
                Button(action: onAction) {
                    Text(actionTitle)
                        .font(.body.weight(.semibold))
                        .frame(minHeight: 44)
                        .padding(.horizontal, AppTheme.Spacing.lg)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(AppTheme.Spacing.xl)
        .frame(maxWidth: .infinity)
    }
}
