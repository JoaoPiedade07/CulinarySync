import Foundation
import UIKit

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case serverError(statusCode: Int)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return String(localized: "error.invalid_url")
        case .invalidResponse:
            return String(localized: "error.invalid_response")
        case .serverError(let statusCode):
            return String(
                format: String(localized: "error.server_status"),
                statusCode
            )
        }
    }
}

final class APIService {
    static let shared = APIService()

    private let session: URLSession
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    private init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
        self.encoder = JSONEncoder()
    }

    func fetchRecommendations(ingredients: [String], topN: Int = 10) async throws -> [Recipe] {
        let url = try makeURL(path: "/recommend")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(
            RecommendRequest(ingredients: ingredients, topN: topN)
        )

        let data = try await performRequest(request)
        return try decoder.decode([Recipe].self, from: data)
    }

    func identifyIngredient(from image: UIImage) async throws -> [IngredientPrediction] {
        guard let jpegData = image.jpegData(compressionQuality: 0.8) else {
            throw URLError(.cannotDecodeContentData)
        }

        let boundary = UUID().uuidString
        let url = try makeURL(path: "/identify-ingredient")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(
            "multipart/form-data; boundary=\(boundary)",
            forHTTPHeaderField: "Content-Type"
        )
        request.httpBody = multipartBody(
            fieldName: "file",
            fileName: "photo.jpg",
            mimeType: "image/jpeg",
            fileData: jpegData,
            boundary: boundary
        )

        let data = try await performRequest(request)
        return try decoder.decode(IdentifyResponse.self, from: data).predictions
    }

    private func makeURL(path: String) throws -> URL {
        guard let url = URL(string: "\(APIConfig.baseURL)\(path)") else {
            throw APIError.invalidURL
        }
        return url
    }

    private func performRequest(_ request: URLRequest) async throws -> Data {
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        }

        return data
    }

    private func multipartBody(
        fieldName: String,
        fileName: String,
        mimeType: String,
        fileData: Data,
        boundary: String
    ) -> Data {
        var body = Data()
        body.append("--\(boundary)\r\n".data(using: .utf8)!)
        body.append(
            "Content-Disposition: form-data; name=\"\(fieldName)\"; filename=\"\(fileName)\"\r\n"
                .data(using: .utf8)!
        )
        body.append("Content-Type: \(mimeType)\r\n\r\n".data(using: .utf8)!)
        body.append(fileData)
        body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)
        return body
    }
}
