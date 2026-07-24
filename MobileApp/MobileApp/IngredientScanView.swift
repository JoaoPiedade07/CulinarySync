import SwiftUI

struct IngredientScanView: View {
    @Bindable var store: IngredientStore
    @Binding var selectedTab: Int

    @State private var selectedImage: UIImage?
    @State private var showCamera = false
    @State private var showPhotoLibrary = false
    @State private var predictions: [IngredientPrediction] = []
    @State private var selectedPrediction: IngredientPrediction?
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showAddedConfirmation = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.culinaryBackground.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 28) {
                        imagePreview
                        captureButtons

                        if selectedImage != nil {
                            identifyButton
                        }

                        if let errorMessage {
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }

                        if !predictions.isEmpty {
                            resultsSection
                        }

                        Spacer(minLength: 20)
                    }
                    .padding(.top, 12)
                }
            }
            .navigationTitle(String(localized: "scan.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.light, for: .navigationBar)
            .sheet(isPresented: $showCamera) {
                ImagePicker(selectedImage: $selectedImage, sourceType: .camera)
                    .ignoresSafeArea()
            }
            .sheet(isPresented: $showPhotoLibrary) {
                ImagePicker(selectedImage: $selectedImage, sourceType: .photoLibrary)
                    .ignoresSafeArea()
            }
            .onChange(of: selectedImage) { _, _ in
                predictions = []
                selectedPrediction = nil
                errorMessage = nil
                showAddedConfirmation = false
            }
        }
    }

    private var imagePreview: some View {
        Group {
            if let image = selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(height: 280)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            } else {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(Color.culinaryCard)
                    .frame(height: 280)
                    .overlay {
                        VStack(spacing: 10) {
                            Image(systemName: "leaf")
                                .font(.system(size: 40, weight: .light))
                                .foregroundColor(.culinarySecondaryAccent)

                            Text("scan.capture_hint")
                                .font(.subheadline)
                                .foregroundColor(.culinaryTextSecondary)
                        }
                    }
            }
        }
        .padding(.horizontal)
    }

    private var captureButtons: some View {
        HStack(spacing: 12) {
            Button {
                showCamera = true
            } label: {
                Label(String(localized: "scan.camera"), systemImage: "camera")
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .background(Color.culinaryAccent)
            .foregroundColor(.white)
            .clipShape(Capsule())

            Button {
                showPhotoLibrary = true
            } label: {
                Label(String(localized: "scan.gallery"), systemImage: "photo")
                    .font(.subheadline.weight(.medium))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
            }
            .background(Color.culinaryCard)
            .foregroundColor(.culinaryAccent)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(Color.culinaryAccent.opacity(0.3), lineWidth: 1)
            )
        }
        .padding(.horizontal)
    }

    private var identifyButton: some View {
        Button {
            Task { await identify() }
        } label: {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("scan.identify")
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
        }
        .background(Color.culinarySecondaryAccent)
        .foregroundColor(.white)
        .clipShape(Capsule())
        .disabled(isLoading)
        .padding(.horizontal)
    }

    private var resultsSection: some View {
        VStack(spacing: 16) {
            if let selectedPrediction {
                resultCard(selectedPrediction, isPrimary: true)
            }

            if predictions.count > 1 {
                VStack(alignment: .leading, spacing: 10) {
                    Text("scan.alternatives")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.culinaryTextSecondary)
                        .padding(.horizontal)

                    ForEach(predictions.dropFirst()) { prediction in
                        PredictionRow(
                            prediction: prediction,
                            isSelected: selectedPrediction?.ingredient == prediction.ingredient
                        ) {
                            selectedPrediction = prediction
                            showAddedConfirmation = false
                        }
                    }
                }
            }

            if selectedPrediction != nil {
                actionButtons
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 12) {
            if showAddedConfirmation {
                Label(String(localized: "scan.added_confirmation"), systemImage: "checkmark.circle.fill")
                    .font(.footnote.weight(.medium))
                    .foregroundColor(.culinarySecondaryAccent)
            }

            Button {
                guard let selectedPrediction else { return }
                store.addIngredient(selectedPrediction.ingredient)
                showAddedConfirmation = true
            } label: {
                Text("scan.add_ingredient")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .background(Color.culinaryCard)
            .foregroundColor(.culinaryAccent)
            .clipShape(Capsule())
            .overlay(
                Capsule().stroke(Color.culinaryAccent.opacity(0.35), lineWidth: 1)
            )

            Button {
                guard let selectedPrediction else { return }
                store.addIngredient(selectedPrediction.ingredient)
                store.requestRecipeSearch()
                selectedTab = 0
            } label: {
                Text("scan.find_recipes")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
            }
            .background(Color.culinaryAccent)
            .foregroundColor(.white)
            .clipShape(Capsule())
        }
        .padding(.horizontal)
    }

    private func resultCard(_ prediction: IngredientPrediction, isPrimary: Bool) -> some View {
        VStack(spacing: 6) {
            Text("scan.detected_label")
                .font(.caption2.weight(.semibold))
                .tracking(1.5)
                .foregroundColor(.culinaryTextSecondary)

            Text(prediction.ingredient.capitalized)
                .font(.system(size: isPrimary ? 32 : 24, weight: .semibold, design: .rounded))
                .foregroundColor(.culinaryTextPrimary)

            HStack(spacing: 6) {
                Circle()
                    .fill(confidenceColor(prediction.confidence))
                    .frame(width: 8, height: 8)

                Text(
                    String(
                        format: String(localized: "scan.confidence"),
                        Int(prediction.confidence * 100)
                    )
                )
                .font(.footnote)
                .foregroundColor(.culinaryTextSecondary)
            }
            .padding(.top, 2)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .background(Color.culinaryCard)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal)
        .onTapGesture {
            selectedPrediction = prediction
            showAddedConfirmation = false
        }
    }

    private func confidenceColor(_ confidence: Double) -> Color {
        switch confidence {
        case 0.7...: return .culinarySecondaryAccent
        case 0.4..<0.7: return .orange
        default: return .red
        }
    }

    @MainActor
    private func identify() async {
        guard let image = selectedImage else { return }

        isLoading = true
        errorMessage = nil
        predictions = []
        selectedPrediction = nil
        showAddedConfirmation = false

        do {
            predictions = try await APIService.shared.identifyIngredient(from: image)
            selectedPrediction = predictions.first
        } catch {
            errorMessage = String(localized: "scan.error.connection")
        }

        isLoading = false
    }
}

private struct PredictionRow: View {
    let prediction: IngredientPrediction
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack {
                Text(prediction.ingredient.capitalized)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.culinaryTextPrimary)

                Spacer()

                Text("\(Int(prediction.confidence * 100))%")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.culinaryTextSecondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(isSelected ? Color.culinarySecondaryAccent.opacity(0.12) : Color.culinaryCard)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(
                        isSelected ? Color.culinarySecondaryAccent : Color.clear,
                        lineWidth: 1.5
                    )
            )
        }
        .padding(.horizontal)
    }
}

#Preview {
    IngredientScanView(store: IngredientStore(), selectedTab: .constant(1))
}
