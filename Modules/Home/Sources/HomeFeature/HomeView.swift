import MakanDuluCommon
import RestaurantModule
import SwiftUI

public struct HomeView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @ObservedObject private var viewModel: HomeViewModel

    public init(viewModel: HomeViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                if viewModel.isFromOfflineCache {
                    offlineBanner
                }

                if viewModel.availableCities.count > 1 {
                    cityFilterStrip
                }

                ratingFilterSection

                contentView
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .padding(.vertical, AppTheme.Spacing.md)
        }
        .background(AppTheme.screenBackground)
        .navigationTitle(languageManager.localized("home.title"))
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                sortMenu
            }
        }
        .refreshable {
            viewModel.loadRestaurants(isRefreshing: true)
        }
        .onAppear {
            viewModel.loadIfNeeded()
        }
    }

    private var offlineBanner: some View {
        HStack(spacing: AppTheme.Spacing.sm) {
            Image(systemName: "icloud.slash.fill")
                .font(.subheadline)
                .foregroundColor(.accentColor)
                .accessibilityHidden(true)

            Text(languageManager.localized("home.offline_banner"))
                .font(.caption.weight(.medium))
                .foregroundColor(.primary)

            Spacer()
        }
        .padding(.horizontal, AppTheme.Spacing.md)
        .padding(.vertical, AppTheme.Spacing.sm)
        .background(Color.accentColor.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
    }

    private var cityFilterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.sm) {
                ForEach(viewModel.availableCities, id: \.self) { city in
                    let isSelected = viewModel.selectedCity == city
                    let label = city == HomeViewModel.allCitiesOption
                        ? languageManager.localized("common.all")
                        : city
                    Button {
                        HapticHelper.impact(.light)
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.selectCity(city)
                        }
                    } label: {
                        Text(label)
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
                    .accessibilityLabel(languageManager.localizedFormat("home.filter.city.accessibility", label))
                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                }
            }
            .padding(.vertical, 2)
        }
    }

    private var ratingFilterSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(languageManager.localized("home.filter.rating.title"))
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)

            HStack(spacing: AppTheme.Spacing.sm) {
                ForEach(RatingFilterOption.allCases) { option in
                    let isSelected = viewModel.selectedRatingFilter == option
                    Button {
                        HapticHelper.impact(.light)
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.selectRatingFilter(option)
                        }
                    } label: {
                        HStack(spacing: 4) {
                            if option != .all {
                                Image(systemName: "star.fill")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(isSelected ? .white : AppTheme.ratingStarColor)
                            }
                            Text(languageManager.localized(option.localizationKey))
                                .font(.caption.weight(.semibold))
                                .monospacedDigit()
                        }
                        .foregroundColor(isSelected ? .white : .primary)
                        .padding(.horizontal, 12)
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
                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                }
            }
        }
    }

    private var sortMenu: some View {
        Menu {
            ForEach(RestaurantSortOption.allCases) { option in
                Button {
                    HapticHelper.impact(.light)
                    viewModel.selectSortOption(option)
                } label: {
                    if viewModel.sortOption == option {
                        Label(languageManager.localized(option.localizationKey), systemImage: "checkmark")
                    } else {
                        Text(languageManager.localized(option.localizationKey))
                    }
                }
            }
        } label: {
            Label(languageManager.localized("home.sort.label"), systemImage: "arrow.up.arrow.down")
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(languageManager.localized("home.sort.accessibility"))
    }

    @ViewBuilder
    private var contentView: some View {
        switch viewModel.state {
        case .idle, .loading:
            LoadingSkeletonListView(rowCount: 6)
        case .error(let message):
            ErrorStateView(message: message) {
                viewModel.loadRestaurants()
            }
            .padding(.top, AppTheme.Spacing.xl)
        case .empty:
            EmptyStateView(
                systemImage: "fork.knife.circle",
                title: languageManager.localized("home.empty.title"),
                message: languageManager.localized("home.empty.message"),
                actionTitle: languageManager.localized("home.empty.action")
            ) {
                viewModel.resetFilters()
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
