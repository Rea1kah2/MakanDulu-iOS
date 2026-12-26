import MakanDuluCommon
import SwiftUI

struct AddReviewSheet: View {
    @EnvironmentObject private var languageManager: LanguageManager
    let restaurantName: String
    @ObservedObject var viewModel: DetailViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text(languageManager.localizedFormat("review.header", restaurantName))
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.secondary)
                }

                Section(languageManager.localized("review.name.section")) {
                    TextField(languageManager.localized("review.name.placeholder"), text: $viewModel.reviewerName)
                        .textContentType(.name)
                        .submitLabel(.next)

                    if viewModel.reviewerName.trimmingCharacters(in: .whitespacesAndNewlines).count < 2 {
                        Text(languageManager.localized("review.name.hint"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                Section(languageManager.localized("review.body.section")) {
                    TextEditor(text: $viewModel.reviewText)
                        .frame(minHeight: 110)

                    if viewModel.reviewText.trimmingCharacters(in: .whitespacesAndNewlines).count < 5 {
                        Text(languageManager.localized("review.body.hint"))
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }

                if let errorMessage = viewModel.reviewErrorMessage {
                    Section {
                        Text(errorMessage)
                            .font(.caption.weight(.medium))
                            .foregroundColor(.red)
                    }
                }

                Section {
                    Button {
                        HapticHelper.impact(.medium)
                        viewModel.submitReview()
                    } label: {
                        HStack {
                            Spacer()
                            if viewModel.isSubmittingReview {
                                ProgressView()
                                    .tint(.white)
                                    .padding(.trailing, AppTheme.Spacing.xs)
                            }
                            Text(
                                viewModel.isSubmittingReview
                                    ? languageManager.localized("review.submitting")
                                    : languageManager.localized("review.submit")
                            )
                            .font(.body.weight(.semibold))
                            Spacer()
                        }
                        .frame(minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!viewModel.isReviewFormValid || viewModel.isSubmittingReview)
                    .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle(languageManager.localized("review.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(languageManager.localized("common.cancel")) {
                        dismiss()
                    }
                    .frame(minWidth: 44, minHeight: 44)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
