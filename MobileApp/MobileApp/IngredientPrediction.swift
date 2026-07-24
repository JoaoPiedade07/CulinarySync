import UIKit

struct IngredientPrediction: Codable {
    let ingredient: String
    let confidence: Double
}

struct IdentifyResponse: Codable {
    let predictions: [IngredientPrediction]
}

func identifyIngredient(from image: UIImage) async throws -> [IngredientPrediction] {
    guard let jpegData = image.jpegData(compressionQuality: 0.8) else {
        throw URLError(.cannotDecodeContentData)
    }

    let boundary = UUID().uuidString
    guard let url = URL(string: "\(APIConfig.baseURL)/identify-ingredient") else {
        throw URLError(.badURL)
    }

    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

    var body = Data()
    body.append("--\(boundary)\r\n".data(using: .utf8)!)
    body.append("Content-Disposition: form-data; name=\"file\"; filename=\"photo.jpg\"\r\n".data(using: .utf8)!)
    body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
    body.append(jpegData)
    body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

    request.httpBody = body

    let (data, response) = try await URLSession.shared.data(for: request)

    guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
        throw URLError(.badServerResponse)
    }

    let decoded = try JSONDecoder().decode(IdentifyResponse.self, from: data)
    return decoded.predictions
}
