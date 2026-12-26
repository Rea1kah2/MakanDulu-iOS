import MakanDuluCommon
import RestaurantModule
import SwiftUI

public struct FavoriteView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @ObservedObject private var viewModel: FavoriteViewModel
    private let onExploreHome: () -> Void

    public init(viewModel: FavoriteViewModel, onExploreHome: @escaping () -> Void) {
        self.viewModel = viewModel
        self.onExploreHome = onExploreHome
    }

    public var body: some View {
        Group {
            if viewModel.favorites.isEmpty {
                ScrollView {
                    EmptyStateView(
                        systemImage: "heart.slash",
                        title: languageManager.localized("favorite.empty.title"),
                        message: languageManager.localized("favorite.empty.message"),
                        actionTitle: languageManager.localized("favorite.empty.action"),
                        onAction: {
                            HapticHelper.impact(.light)
                            onExploreHome()
                        }
                    )
                    .padding(.top, 72)
                }
                .background(AppTheme.screenBackground)
            } else {
                List {
                    ForEach(viewModel.favorites) { restaurant in
                        ZStack {
                            NavigationLink(value: restaurant.id) {
                                EmptyView()
                            }
                            .opacity(0)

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
                        .listRowInsets(
                            EdgeInsets(
                                top: AppTheme.Spacing.sm,
                                leading: AppTheme.Spacing.lg,
                                bottom: AppTheme.Spacing.sm,
                                trailing: AppTheme.Spacing.lg
                            )
                        )
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                HapticHelper.notify(.warning)
                                viewModel.removeFavorite(id: restaurant.id)
                            } label: {
                                Label(languageManager.localized("favorite.delete"), systemImage: "trash")
                            }
                        }
                    }
                }
                .listStyle(.plain)
                .background(AppTheme.screenBackground)
            }
        }
        .navigationTitle(languageManager.localized("favorite.title"))
        .alert(
            languageManager.localized("favorite.error_title"),
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button(languageManager.localized("common.understood"), role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}
