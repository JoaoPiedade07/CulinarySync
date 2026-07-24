import SwiftUI

// MARK: - Paleta de cores do tema
extension Color {
    static let culinaryBackground = Color(red: 0.98, green: 0.97, blue: 0.94)
    static let culinaryAccent = Color(red: 0.80, green: 0.42, blue: 0.25)      // terracota
    static let culinarySecondaryAccent = Color(red: 0.42, green: 0.53, blue: 0.38) // sálvia
    static let culinaryCard = Color.white
    static let culinaryTextSecondary = Color(red: 0.55, green: 0.52, blue: 0.48)
    static let culinaryTextPrimary = Color(red: 0.15, green: 0.13, blue: 0.11)
}

struct IngredientScanView: View {
    @State private var selectedImage: UIImage?
    @State private var showCamera = false
    @State private var showPhotoLibrary = false
    @State private var predictions: [IngredientPrediction] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationView {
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

                        if let topPrediction = predictions.first {
                            resultCard(topPrediction)
                        }

                        Spacer(minLength: 20)
                    }
                    .padding(.top, 12)
                }
            }
            .navigationTitle("Identificar Ingrediente")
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
        }
    }

    // MARK: - Preview da imagem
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
                    .overlay(
                        VStack(spacing: 10) {
                            Image(systemName: "leaf")
                                .font(.system(size: 40, weight: .light))
                                .foregroundColor(.culinarySecondaryAccent)
                            Text("Tira uma foto do ingrediente")
                                .font(.subheadline)
                                .foregroundColor(.culinaryTextSecondary)
                        }
                    )
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Botões de captura
    private var captureButtons: some View {
        HStack(spacing: 12) {
            Button {
                showCamera = true
            } label: {
                Label("Câmara", systemImage: "camera")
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
                Label("Galeria", systemImage: "photo")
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

    // MARK: - Botão identificar
    private var identifyButton: some View {
        Button {
            Task { await identify() }
        } label: {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Identificar")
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

    // MARK: - Card de resultado
    private func resultCard(_ prediction: IngredientPrediction) -> some View {
        VStack(spacing: 6) {
            Text("DETETEI")
                .font(.caption2.weight(.semibold))
                .tracking(1.5)
                .foregroundColor(.culinaryTextSecondary)

            Text(prediction.ingredient.capitalized)
                .font(.system(size: 32, weight: .semibold, design: .rounded))
                .foregroundColor(.culinaryTextPrimary)

            HStack(spacing: 6) {
                Circle()
                    .fill(confidenceColor(prediction.confidence))
                    .frame(width: 8, height: 8)
                Text("\(Int(prediction.confidence * 100))% de confiança")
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
    }

    private func confidenceColor(_ confidence: Double) -> Color {
        switch confidence {
        case 0.7...: return .culinarySecondaryAccent
        case 0.4..<0.7: return .orange
        default: return .red
        }
    }

    @MainActor
    func identify() async {
        guard let image = selectedImage else { return }

        isLoading = true
        errorMessage = nil
        predictions = []

        do {
            predictions = try await identifyIngredient(from: image)
        } catch {
            errorMessage = "Não foi possível identificar o ingrediente. Verifica se o backend está a correr."
        }

        isLoading = false
    }
}

#Preview {
    IngredientScanView()
}
