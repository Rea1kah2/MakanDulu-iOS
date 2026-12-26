import MakanDuluCommon
import SwiftUI

struct EditProfileSheet: View {
    @EnvironmentObject private var languageManager: LanguageManager
    @ObservedObject var viewModel: AboutViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showResetConfirmation = false

    var body: some View {
        NavigationStack {
            Form {
                Section(languageManager.localized("profile.section.identity")) {
                    TextField(languageManager.localized("profile.name.placeholder"), text: $viewModel.draftName)
                        .textContentType(.name)
                    TextField(languageManager.localized("profile.role.placeholder"), text: $viewModel.draftRole)
                    if viewModel.draftName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        Text(languageManager.localized("profile.name.hint"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Section(languageManager.localized("profile.section.bio")) {
                    TextEditor(text: $viewModel.draftBio)
                        .frame(minHeight: 90)
                }

                Section(languageManager.localized("profile.section.links")) {
                    TextField(languageManager.localized("profile.email.placeholder"), text: $viewModel.draftEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField(languageManager.localized("profile.github.placeholder"), text: $viewModel.draftGithubURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    TextField(
                        languageManager.localized("profile.linkedin.placeholder"),
                        text: $viewModel.draftLinkedinURL
                    )
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                }

                if let errorMessage = viewModel.validationError {
                    Section {
                        Text(errorMessage)
                            .font(.caption.weight(.medium))
                            .foregroundColor(.red)
                    }
                }

                Section {
                    Button {
                        HapticHelper.notify(.success)
                        viewModel.saveProfile()
                    } label: {
                        Text(languageManager.localized("profile.save"))
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!viewModel.isDraftValid)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)

                    Button(role: .destructive) {
                        showResetConfirmation = true
                    } label: {
                        Text(languageManager.localized("profile.reset"))
                            .font(.body.weight(.medium))
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                }
            }
            .navigationTitle(languageManager.localized("profile.edit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(languageManager.localized("common.cancel")) {
                        dismiss()
                    }
                    .frame(minWidth: 44, minHeight: 44)
                }
            }
            .confirmationDialog(
                languageManager.localized("profile.reset.confirm_title"),
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button(languageManager.localized("profile.reset"), role: .destructive) {
                    HapticHelper.notify(.warning)
                    viewModel.resetToDefault()
                }
                Button(languageManager.localized("common.cancel"), role: .cancel) {}
            } message: {
                Text(languageManager.localized("profile.reset.confirm_message"))
            }
        }
        .presentationDetents([.medium, .large])
    }
}
