import SwiftUI

struct IngredientScanView: View {
    @State private var selectedImage: UIImage?
    @State private var showCamera = false
    @State private var showPhotoLibrary = false
    @State private var predictions: [IngredientPrediction] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    if let image = selectedImage {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 300)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                            .padding(.horizontal)
                    } else {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color(.secondarySystemBackground))
                            .frame(height: 300)
                            .overlay(
                                VStack(spacing: 8) {
                                    Image(systemName: "camera.viewfinder")
                                        .font(.system(size: 50))
                                        .foregroundColor(.secondary)
                                    Text("Tira uma foto do ingrediente")
                                        .foregroundColor(.secondary)
                                }
                            )
                            .padding(.horizontal)
                    }

                    HStack(spacing: 16) {
                        Button {
                            showCamera = true
                        } label: {
                            Label("Câmara", systemImage: "camera.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)

                        Button {
                            showPhotoLibrary = true
                        } label: {
                            Label("Galeria", systemImage: "photo.on.rectangle")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding(.horizontal)

                    if selectedImage != nil {
                        Button {
                            Task { await identify() }
                        } label: {
                            if isLoading {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                            } else {
                                Text("Identificar ingrediente")
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                        .disabled(isLoading)
                        .padding(.horizontal)
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .padding(.horizontal)
                    }

                    if let topPrediction = predictions.first {
                        VStack(spacing: 8) {
                            Text("Detetei:")
                                .font(.subheadline)
                                .foregroundColor(.secondary)

                            Text(topPrediction.ingredient.capitalized)
                                .font(.system(size: 34, weight: .bold))

                            Text("\(Int(topPrediction.confidence * 100))% de confiança")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 24)
                        .background(Color(.secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .padding(.horizontal)
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Scan Ingrediente")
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
