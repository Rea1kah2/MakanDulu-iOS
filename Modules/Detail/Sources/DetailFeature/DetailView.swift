import Kingfisher
import MakanDuluCommon
import RestaurantModule
import SwiftUI

public struct DetailView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @StateObject private var viewModel: DetailViewModel

    public init(viewModel: DetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    public var body: some View {
        ScrollView {
            detailContent
        }
        .background(AppTheme.screenBackground)
        .navigationTitle(languageManager.localized("detail.title"))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                shareButton
                favoriteButton
            }
        }
        .onAppear {
            viewModel.loadIfNeeded()
        }
        .sheet(isPresented: $viewModel.showAddReviewSheet) {
            if case .loaded(let detail) = viewModel.state {
                AddReviewSheet(restaurantName: detail.name, viewModel: viewModel)
            }
        }
        .alert(
            languageManager.localized("detail.favorite.error_title"),
            isPresented: Binding(
                get: { viewModel.favoriteErrorMessage != nil },
                set: { if !$0 { viewModel.favoriteErrorMessage = nil } }
            )
        ) {
            Button(languageManager.localized("common.understood"), role: .cancel) {}
        } message: {
            Text(viewModel.favoriteErrorMessage ?? "")
        }
    }

    @ViewBuilder
    private var shareButton: some View {
        if case .loaded(let detail) = viewModel.state {
            let shareText = viewModel.shareMessage(
                for: detail,
                template: languageManager.localized("detail.share.template")
            )
            ShareLink(item: shareText) {
                Image(systemName: "square.and.arrow.up")
                    .font(.body.weight(.semibold))
                    .frame(minWidth: 44, minHeight: 44)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(languageManager.localized("detail.share.label"))
        }
    }

    private var favoriteButton: some View {
        Button {
            HapticHelper.notify(viewModel.isFavorite ? .warning : .success)
            viewModel.toggleFavorite()
        } label: {
            Image(systemName: viewModel.isFavorite ? "heart.fill" : "heart")
                .font(.body.weight(.semibold))
                .foregroundColor(viewModel.isFavorite ? .accentColor : .primary)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .disabled(isDetailUnavailable)
        .accessibilityLabel(
            languageManager.localized(viewModel.isFavorite ? "detail.favorite.remove" : "detail.favorite.add")
        )
    }

    private var isDetailUnavailable: Bool {
        if case .loaded = viewModel.state {
            return false
        }
        return true
    }

    @ViewBuilder
    private var detailContent: some View {
        switch viewModel.state {
        case .idle, .loading:
            detailSkeleton
        case .error(let message):
            ErrorStateView(message: message) {
                viewModel.loadDetail()
            }
            .padding(.top, AppTheme.Spacing.xl)
        case .empty:
            EmptyStateView(
                systemImage: "fork.knife.circle",
                title: languageManager.localized("detail.empty.title"),
                message: languageManager.localized("detail.empty.message")
            )
            .padding(.top, AppTheme.Spacing.xl)
        case .loaded(let detail):
            VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                heroImage(url: detail.largeImageURL)

                VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                    headerSection(detail)
                    descriptionSection(detail.description)
                    menuSection(
                        title: languageManager.localized("detail.section.foods"),
                        items: detail.foods,
                        icon: "fork.knife"
                    )
                    menuSection(
                        title: languageManager.localized("detail.section.drinks"),
                        items: detail.drinks,
                        icon: "cup.and.saucer.fill"
                    )
                    reviewsSection(detail)
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
    }

    private var detailSkeleton: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
            Rectangle()
                .fill(Color(uiColor: .tertiarySystemFill))
                .frame(height: 240)
                .shimmering()

            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color(uiColor: .tertiarySystemFill))
                    .frame(width: 220, height: 26)
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color(uiColor: .tertiarySystemFill))
                    .frame(width: 180, height: 16)
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(uiColor: .tertiarySystemFill))
                    .frame(height: 110)
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color(uiColor: .tertiarySystemFill))
                    .frame(height: 130)
            }
            .padding(.horizontal, AppTheme.Spacing.lg)
            .shimmering()
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(languageManager.localized("common.loading.detail"))
    }

    @ViewBuilder
    private func heroImage(url: URL?) -> some View {
        if let url = url {
            KFImage(url)
                .placeholder {
                    ZStack {
                        Color(uiColor: .tertiarySystemFill)
                        ProgressView()
                            .tint(.accentColor)
                    }
                    .shimmering()
                }
                .fade(duration: 0.25)
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 240)
                .clipped()
                .accessibilityHidden(true)
        } else {
            ZStack {
                Color(uiColor: .tertiarySystemFill)
                Image(systemName: "fork.knife")
                    .font(.largeTitle)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 220)
            .accessibilityHidden(true)
        }
    }

    private func headerSection(_ detail: RestaurantDetailModel) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack(alignment: .top, spacing: AppTheme.Spacing.md) {
                Text(detail.name)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.primary)

                Spacer(minLength: AppTheme.Spacing.sm)

                RatingBadge(rating: detail.rating)
            }

            Label("\(detail.city) • \(detail.address)", systemImage: "mappin.and.ellipse")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if !detail.categories.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: AppTheme.Spacing.sm) {
                        ForEach(detail.categories, id: \.self) { category in
                            Text(category)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.accentColor)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.accentColor.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(.top, 2)
            }
        }
    }

    private func descriptionSection(_ text: String) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text(languageManager.localized("detail.section.about"))
                .font(.headline)
                .foregroundColor(.primary)

            Text(text.isEmpty ? languageManager.localized("detail.description.fallback") : text)
                .font(.body)
                .foregroundColor(.secondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
    }

    @ViewBuilder
    private func menuSection(title: String, items: [String], icon: String) -> some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                Label(title, systemImage: icon)
                    .font(.headline)
                    .foregroundColor(.primary)

                let columns = [GridItem(.adaptive(minimum: 140), spacing: AppTheme.Spacing.sm)]
                LazyVGrid(columns: columns, alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                            .padding(.horizontal, AppTheme.Spacing.md)
                            .padding(.vertical, AppTheme.Spacing.sm)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(AppTheme.screenBackground)
                            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
                    }
                }
            }
            .padding(AppTheme.Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
        }
    }

    private func reviewsSection(_ detail: RestaurantDetailModel) -> some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Text(languageManager.localized("detail.section.reviews"))
                    .font(.headline)
                    .foregroundColor(.primary)

                Spacer()

                Text("\(detail.customerReviews.count)")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }

            if detail.customerReviews.isEmpty {
                Text(languageManager.localized("detail.reviews.empty"))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                ForEach(detail.customerReviews) { review in
                    ReviewRowView(review: review)
                }
            }

            Button {
                HapticHelper.impact(.light)
                viewModel.presentAddReviewSheet()
            } label: {
                Label(languageManager.localized("detail.review.write"), systemImage: "square.and.pencil")
                    .font(.body.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, AppTheme.Spacing.xs)
        }
        .padding(AppTheme.Spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.md, style: .continuous))
    }
}

private struct ReviewRowView: View {
    let review: CustomerReviewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(review.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primary)

                Spacer()

                Text(review.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Text(review.review)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AppTheme.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.screenBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.Radius.sm, style: .continuous))
    }
}
