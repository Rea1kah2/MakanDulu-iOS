import MakanDuluCommon
import SwiftUI

public struct AboutView: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @ObservedObject private var viewModel: AboutViewModel

    public init(viewModel: AboutViewModel) {
        self.viewModel = viewModel
    }

    private var appVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "2.0.0"
    }

    public var body: some View {
        List {
            Section {
                profileHeader
            }

            Section(languageManager.localized("about.section.language")) {
                Picker(
                    languageManager.localized("about.section.language"),
                    selection: Binding(
                        get: { languageManager.language },
                        set: { newLanguage in
                            HapticHelper.impact(.light)
                            languageManager.setLanguage(newLanguage)
                        }
                    )
                ) {
                    ForEach(AppLanguage.allCases) { option in
                        Text(languageManager.localized(option.displayNameKey))
                            .tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.vertical, AppTheme.Spacing.xs)
            }

            Section(languageManager.localized("about.section.connect")) {
                contactLink(
                    title: languageManager.localized("about.connect.email"),
                    subtitle: viewModel.profile.email,
                    systemImage: "envelope.fill",
                    tint: .accentColor,
                    urlString: "mailto:\(viewModel.profile.email)"
                )

                contactLink(
                    title: languageManager.localized("about.connect.github"),
                    subtitle: shortDisplayURL(viewModel.profile.githubURL),
                    systemImage: "chevron.left.forwardslash.chevron.right",
                    tint: .primary,
                    urlString: viewModel.profile.githubURL
                )

                contactLink(
                    title: languageManager.localized("about.connect.linkedin"),
                    subtitle: viewModel.profile.name,
                    systemImage: "person.2.fill",
                    tint: .indigo,
                    urlString: viewModel.profile.linkedinURL
                )
            }

            Section(languageManager.localized("about.section.app_info")) {
                infoRow(label: languageManager.localized("about.app_info.name"), value: "MakanDulu")
                infoRow(label: languageManager.localized("about.app_info.version"), value: appVersion)
                if let apiURL = URL(string: "https://restaurant-api.dicoding.dev") {
                    Link(destination: apiURL) {
                        HStack {
                            Text(languageManager.localized("about.app_info.source"))
                                .foregroundColor(.primary)
                            Spacer()
                            Text("Dicoding Restaurant API")
                                .foregroundColor(.secondary)
                            Image(systemName: "arrow.up.right")
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.secondary)
                        }
                        .frame(minHeight: 44)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(languageManager.localized("about.title"))
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(languageManager.localized("about.edit")) {
                    HapticHelper.impact(.light)
                    viewModel.prepareEditDraft()
                }
                .frame(minWidth: 44, minHeight: 44)
            }
        }
        .sheet(isPresented: $viewModel.showEditSheet) {
            EditProfileSheet(viewModel: viewModel)
        }
    }

    private var profileHeader: some View {
        VStack(spacing: AppTheme.Spacing.md) {
            Image(viewModel.profile.photoAssetName)
                .resizable()
                .scaledToFill()
                .frame(width: 120, height: 120)
                .clipShape(Circle())
                .overlay(
                    Circle()
                        .stroke(Color.accentColor.opacity(0.4), lineWidth: 3)
                )
                .shadow(color: Color.black.opacity(0.12), radius: 8, x: 0, y: 4)
                .accessibilityLabel(
                    languageManager.localizedFormat("about.photo.accessibility", viewModel.profile.name)
                )

            VStack(spacing: 6) {
                Text(viewModel.profile.name)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.primary)

                Text(viewModel.profile.role)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.accentColor)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Color.accentColor.opacity(0.12))
                    .clipShape(Capsule())
            }

            if !viewModel.profile.bio.isEmpty {
                Text(viewModel.profile.bio)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppTheme.Spacing.lg)
        .padding(.horizontal, AppTheme.Spacing.sm)
    }

    @ViewBuilder
    private func contactLink(
        title: String,
        subtitle: String,
        systemImage: String,
        tint: Color,
        urlString: String
    ) -> some View {
        if let url = URL(string: urlString), !urlString.isEmpty {
            Link(destination: url) {
                HStack(spacing: AppTheme.Spacing.md) {
                    Image(systemName: systemImage)
                        .font(.body.weight(.semibold))
                        .foregroundColor(tint)
                        .frame(width: 30, height: 30)
                        .background(tint.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                        .accessibilityHidden(true)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(title)
                            .font(.body.weight(.medium))
                            .foregroundColor(.primary)
                        Text(subtitle)
                            .font(.caption)
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                    }

                    Spacer(minLength: AppTheme.Spacing.sm)

                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
            }
        }
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundColor(.primary)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
                .monospacedDigit()
        }
        .frame(minHeight: 36)
    }

    private func shortDisplayURL(_ raw: String) -> String {
        raw.replacingOccurrences(of: "https://", with: "")
            .replacingOccurrences(of: "http://", with: "")
    }
}
