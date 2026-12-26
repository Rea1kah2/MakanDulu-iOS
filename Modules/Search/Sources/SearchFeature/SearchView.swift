import MakanDuluCommon
import RestaurantModule
import SwiftUI

public struct SearchView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @ObservedObject private var viewModel: SearchViewModel<DispatchQueue>

    public init(viewModel: SearchViewModel<DispatchQueue>) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                if !viewModel.recentSearches.isEmpty {
                    recentSearchesSection
                }

                suggestionSection

                searchContent
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)
        }
        .background(AppTheme.screenBackground)
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle(languageManager.localized("search.title"))
        .searchable(
            text: $viewModel.query,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: languageManager.localized("search.prompt")
        )
    }

    private var recentSearchesSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text(languageManager.localized("search.recent.title"))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)

                Spacer()

                Button {
                    HapticHelper.impact(.light)
                    viewModel.clearRecentSearches()
                } label: {
                    Text(languageManager.localized("common.clear"))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.accentColor)
                        .frame(minWidth: 44, minHeight: 32)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(viewModel.recentSearches, id: \.self) { term in
                        Button {
                            HapticHelper.impact(.light)
                            viewModel.applySuggestion(term)
                        } label: {
                            Label(term, systemImage: "clock.arrow.circlepath")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.primary)
                                .padding(.horizontal, 12)
                                .frame(minHeight: 44)
                                .background(AppTheme.cardBackground)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(Color(uiColor: .separator).opacity(0.45), lineWidth: 1)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private var suggestionSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text(languageManager.localized("search.suggestions.title"))
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(viewModel.suggestions, id: \.self) { keyword in
                        let isSelected = viewModel.query.caseInsensitiveCompare(keyword) == .orderedSame
                        Button {
                            HapticHelper.impact(.light)
                            viewModel.applySuggestion(keyword)
                        } label: {
                            Text(keyword)
                                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                                .foregroundColor(isSelected ? .white : .primary)
                                .padding(.horizontal, 14)
                                .frame(minHeight: 44)
                                .background(isSelected ? Color.accentColor : AppTheme.cardBackground)
                                .clipShape(Capsule())
                                .overlay(
                                    Capsule()
                                        .stroke(
                                            isSelected ? Color.clear : Color(uiColor: .separator).opacity(0.45),
                                            lineWidth: 1
                                        )
                                )
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(languageManager.localizedFormat("search.suggestion.accessibility", keyword))
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var searchContent: some View {
        switch viewModel.state {
        case .idle:
            EmptyStateView(
                systemImage: "magnifyingglass",
                title: languageManager.localized("search.idle.title"),
                message: languageManager.localized("search.idle.message")
            )
            .padding(.top, AppTheme.Spacing.xl)
        case .loading:
            LoadingSkeletonListView(rowCount: 4)
        case .error(let message):
            ErrorStateView(message: message) {
                viewModel.retryLastSearch()
            }
            .padding(.top, AppTheme.Spacing.xl)
        case .empty:
            EmptyStateView(
                systemImage: "magnifyingglass.circle",
                title: languageManager.localized("search.empty.title"),
                message: languageManager.localizedFormat("search.empty.message", viewModel.activeQuery),
                actionTitle: languageManager.localized("search.empty.action")
            ) {
                viewModel.clearSearch()
            }
            .padding(.top, AppTheme.Spacing.xl)
        case .loaded(let restaurants):
            LazyVStack(spacing: AppTheme.Spacing.md) {
                ForEach(restaurants) { restaurant in
                    NavigationLink(value: restaurant.id) {
                        RestaurantCardRow(
                            item: RestaurantRowDisplayData(
                                name: restaurant.name,
                                city: restaurant.city,
                                description: restaurant.description,
                                rating: restaurant.rating,
                                imageURL: restaurant.smallImageURL
                            )
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}
