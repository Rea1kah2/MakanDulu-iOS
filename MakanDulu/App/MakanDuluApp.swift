import AboutFeature
import DetailFeature
import FavoriteFeature
import HomeFeature
import MakanDuluCommon
import SearchFeature
import SwiftUI

@main
struct MakanDuluApp: App {
    private let container: AppContainer
    @StateObject private var languageManager: LanguageManager
    @StateObject private var homeViewModel: HomeViewModel
    @StateObject private var searchViewModel: SearchViewModel<DispatchQueue>
    @StateObject private var favoriteViewModel: FavoriteViewModel
    @StateObject private var aboutViewModel: AboutViewModel

    init() {
        let appContainer = AppContainer()
        self.container = appContainer
        _languageManager = StateObject(wrappedValue: appContainer.resolveLanguageManager())
        _homeViewModel = StateObject(wrappedValue: appContainer.resolveHomeViewModel())
        _searchViewModel = StateObject(wrappedValue: appContainer.resolveSearchViewModel())
        _favoriteViewModel = StateObject(wrappedValue: appContainer.resolveFavoriteViewModel())
        _aboutViewModel = StateObject(wrappedValue: appContainer.resolveAboutViewModel())
    }

    var body: some Scene {
        WindowGroup {
            RootTabView(
                homeViewModel: homeViewModel,
                searchViewModel: searchViewModel,
                favoriteViewModel: favoriteViewModel,
                aboutViewModel: aboutViewModel,
                makeDetailView: { restaurantId in
                    DetailView(viewModel: container.resolveDetailViewModel(restaurantId: restaurantId))
                }
            )
            .environmentObject(languageManager)
        }
    }
}
