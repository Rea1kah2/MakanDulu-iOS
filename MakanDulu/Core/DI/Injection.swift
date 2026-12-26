import AboutFeature
import DetailFeature
import FavoriteFeature
import Foundation
import HomeFeature
import MakanDuluCommon
import MakanDuluCore
import RestaurantModule
import SearchFeature
import Swinject

final class AppContainer {
    private let container = Container()

    init() {
        registerCore()
        registerDataSources()
        registerRepositories()
        registerDomainLayer()
        registerPresentationLayer()
    }

    func resolveLanguageManager() -> LanguageManager {
        resolveRequired(LanguageManager.self)
    }

    func resolveHomeViewModel() -> HomeViewModel {
        resolveRequired(HomeViewModel.self)
    }

    func resolveSearchViewModel() -> SearchViewModel<DispatchQueue> {
        resolveRequired(SearchViewModel<DispatchQueue>.self)
    }

    func resolveFavoriteViewModel() -> FavoriteViewModel {
        resolveRequired(FavoriteViewModel.self)
    }

    func resolveAboutViewModel() -> AboutViewModel {
        resolveRequired(AboutViewModel.self)
    }

    func resolveDetailViewModel(restaurantId: String) -> DetailViewModel {
        guard let viewModel = container.resolve(DetailViewModel.self, argument: restaurantId) else {
            preconditionFailure("Gagal meresolve DetailViewModel untuk id: \(restaurantId)")
        }
        return viewModel
    }

    private func registerCore() {
        container.register(LanguageManager.self) { _ in
            LanguageManager()
        }
        .inObjectScope(.container)
    }

    private func registerDataSources() {
        container.register(CoreDataStack.self) { _ in
            CoreDataStack(inMemory: false)
        }
        .inObjectScope(.container)

        container.register(RemoteDataSourceProtocol.self) { _ in
            RemoteDataSource()
        }
        .inObjectScope(.container)

        container.register(LocalDataSourceProtocol.self) { resolver in
            guard let stack = resolver.resolve(CoreDataStack.self) else {
                preconditionFailure("CoreDataStack belum terdaftar.")
            }
            return LocalDataSource(stack: stack)
        }
        .inObjectScope(.container)

        container.register(RecentSearchLocalDataSourceProtocol.self) { _ in
            RecentSearchLocalDataSource()
        }
        .inObjectScope(.container)

        container.register(ProfileLocalDataSourceProtocol.self) { _ in
            ProfileLocalDataSource()
        }
        .inObjectScope(.container)
    }

    private func registerRepositories() {
        container.register(GetRestaurantsRepository.self) { resolver in
            guard
                let remote = resolver.resolve(RemoteDataSourceProtocol.self),
                let local = resolver.resolve(LocalDataSourceProtocol.self)
            else {
                preconditionFailure("DataSource restoran belum terdaftar.")
            }
            return GetRestaurantsRepository(remoteDataSource: remote, localDataSource: local)
        }
        .inObjectScope(.container)

        container.register(SearchRestaurantsRepository.self) { resolver in
            guard let remote = resolver.resolve(RemoteDataSourceProtocol.self) else {
                preconditionFailure("RemoteDataSource belum terdaftar.")
            }
            return SearchRestaurantsRepository(remoteDataSource: remote)
        }
        .inObjectScope(.container)

        container.register(GetRestaurantDetailRepository.self) { resolver in
            guard let remote = resolver.resolve(RemoteDataSourceProtocol.self) else {
                preconditionFailure("RemoteDataSource belum terdaftar.")
            }
            return GetRestaurantDetailRepository(remoteDataSource: remote)
        }
        .inObjectScope(.container)

        container.register(AddReviewRepository.self) { resolver in
            guard let remote = resolver.resolve(RemoteDataSourceProtocol.self) else {
                preconditionFailure("RemoteDataSource belum terdaftar.")
            }
            return AddReviewRepository(remoteDataSource: remote)
        }
        .inObjectScope(.container)

        container.register(FavoriteRestaurantRepositoryProtocol.self) { resolver in
            guard let local = resolver.resolve(LocalDataSourceProtocol.self) else {
                preconditionFailure("LocalDataSource belum terdaftar.")
            }
            return FavoriteRestaurantRepository(localDataSource: local)
        }
        .inObjectScope(.container)

        container.register(RecentSearchRepositoryProtocol.self) { resolver in
            guard let local = resolver.resolve(RecentSearchLocalDataSourceProtocol.self) else {
                preconditionFailure("RecentSearchLocalDataSource belum terdaftar.")
            }
            return RecentSearchRepository(localDataSource: local)
        }
        .inObjectScope(.container)

        container.register(ProfileRepositoryProtocol.self) { resolver in
            guard let local = resolver.resolve(ProfileLocalDataSourceProtocol.self) else {
                preconditionFailure("ProfileLocalDataSource belum terdaftar.")
            }
            return ProfileRepository(localDataSource: local)
        }
        .inObjectScope(.container)
    }

    private func registerDomainLayer() {
        container.register(AnyUseCase<Void, HomeFeedResult>.self) { resolver in
            guard let repository = resolver.resolve(GetRestaurantsRepository.self) else {
                preconditionFailure("GetRestaurantsRepository belum terdaftar.")
            }
            return AnyUseCase(Interactor(repository: repository))
        }

        container.register(AnyUseCase<String, [RestaurantModel]>.self) { resolver in
            guard let repository = resolver.resolve(SearchRestaurantsRepository.self) else {
                preconditionFailure("SearchRestaurantsRepository belum terdaftar.")
            }
            return AnyUseCase(SearchUseCase(repository: repository))
        }

        container.register(AnyUseCase<String, RestaurantDetailModel>.self) { resolver in
            guard let repository = resolver.resolve(GetRestaurantDetailRepository.self) else {
                preconditionFailure("GetRestaurantDetailRepository belum terdaftar.")
            }
            return AnyUseCase(Interactor(repository: repository))
        }

        container.register(AnyUseCase<AddReviewRequest, [CustomerReviewModel]>.self) { resolver in
            guard let repository = resolver.resolve(AddReviewRepository.self) else {
                preconditionFailure("AddReviewRepository belum terdaftar.")
            }
            return AnyUseCase(AddReviewUseCase(repository: repository))
        }

        container.register(ProfileUseCaseProtocol.self) { resolver in
            guard let repository = resolver.resolve(ProfileRepositoryProtocol.self) else {
                preconditionFailure("ProfileRepository belum terdaftar.")
            }
            return ProfileInteractor(repository: repository)
        }
    }

    private func registerPresentationLayer() {
        container.register(HomeViewModel.self) { resolver in
            guard let useCase = resolver.resolve(AnyUseCase<Void, HomeFeedResult>.self) else {
                preconditionFailure("HomeUseCase belum terdaftar.")
            }
            return HomeViewModel(homeUseCase: useCase)
        }

        container.register(SearchViewModel<DispatchQueue>.self) { resolver in
            guard
                let useCase = resolver.resolve(AnyUseCase<String, [RestaurantModel]>.self),
                let recentRepo = resolver.resolve(RecentSearchRepositoryProtocol.self)
            else {
                preconditionFailure("Dependensi SearchViewModel belum terdaftar.")
            }
            return SearchViewModel<DispatchQueue>(
                searchUseCase: useCase,
                recentSearchRepository: recentRepo
            )
        }

        container.register(FavoriteViewModel.self) { resolver in
            guard let repository = resolver.resolve(FavoriteRestaurantRepositoryProtocol.self) else {
                preconditionFailure("FavoriteRepository belum terdaftar.")
            }
            return FavoriteViewModel(favoriteRepository: repository)
        }

        container.register(AboutViewModel.self) { resolver in
            guard let useCase = resolver.resolve(ProfileUseCaseProtocol.self) else {
                preconditionFailure("ProfileUseCase belum terdaftar.")
            }
            return AboutViewModel(profileUseCase: useCase)
        }

        container.register(DetailViewModel.self) { resolver, restaurantId in
            guard
                let detailUseCase = resolver.resolve(AnyUseCase<String, RestaurantDetailModel>.self),
                let reviewUseCase = resolver.resolve(AnyUseCase<AddReviewRequest, [CustomerReviewModel]>.self),
                let favoriteRepo = resolver.resolve(FavoriteRestaurantRepositoryProtocol.self),
                let profileRepo = resolver.resolve(ProfileRepositoryProtocol.self)
            else {
                preconditionFailure("Dependensi DetailViewModel belum terdaftar.")
            }
            return DetailViewModel(
                restaurantId: restaurantId,
                detailUseCase: detailUseCase,
                addReviewUseCase: reviewUseCase,
                favoriteRepository: favoriteRepo,
                profileRepository: profileRepo
            )
        }
    }

    private func resolveRequired<T>(_ type: T.Type) -> T {
        guard let resolved = container.resolve(type) else {
            preconditionFailure("Dependensi \(type) belum terdaftar di AppContainer.")
        }
        return resolved
    }
}
