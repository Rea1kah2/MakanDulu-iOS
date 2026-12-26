import AboutFeature
import FavoriteFeature
import HomeFeature
import MakanDuluCommon
import SearchFeature
import SwiftUI

enum MainTab: Hashable {
    case home
    case search
    case favorite
    case about
}

struct RootTabView<DetailContent: View>: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @ObservedObject var homeViewModel: HomeViewModel
    @ObservedObject var searchViewModel: SearchViewModel<DispatchQueue>
    @ObservedObject var favoriteViewModel: FavoriteViewModel
    @ObservedObject var aboutViewModel: AboutViewModel
    let makeDetailView: (String) -> DetailContent

    @State private var selectedTab: MainTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                HomeView(viewModel: homeViewModel)
                    .navigationDestination(for: String.self) { restaurantId in
                        makeDetailView(restaurantId)
                    }
            }
            .tabItem {
                Label(
                    languageManager.localized("tab.home"),
                    systemImage: selectedTab == .home ? "house.fill" : "house"
                )
            }
            .tag(MainTab.home)

            NavigationStack {
                SearchView(viewModel: searchViewModel)
                    .navigationDestination(for: String.self) { restaurantId in
                        makeDetailView(restaurantId)
                    }
            }
            .tabItem {
                Label(languageManager.localized("tab.search"), systemImage: "magnifyingglass")
            }
            .tag(MainTab.search)

            NavigationStack {
                FavoriteView(
                    viewModel: favoriteViewModel,
                    onExploreHome: {
                        selectedTab = .home
                    }
                )
                .navigationDestination(for: String.self) { restaurantId in
                    makeDetailView(restaurantId)
                }
            }
            .tabItem {
                Label(
                    languageManager.localized("tab.favorite"),
                    systemImage: selectedTab == .favorite ? "heart.fill" : "heart"
                )
            }
            .tag(MainTab.favorite)

            NavigationStack {
                AboutView(viewModel: aboutViewModel)
            }
            .tabItem {
                Label(
                    languageManager.localized("tab.about"),
                    systemImage: selectedTab == .about ? "person.fill" : "person"
                )
            }
            .tag(MainTab.about)
        }
        .tint(.accentColor)
    }
}
