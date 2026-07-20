import Foundation

struct Recipe: Codable, Identifiable {
    let id: Int
    let name: String
    let matches: Int
    let coverage: Double
    let ingredientsList: [String]
    let imageUrl: String?

    enum CodingKeys: String, CodingKey {
        case id, name, matches, coverage
        case ingredientsList = "ingredients_list"
        case imageUrl = "image_url"
    }
}

struct RecommendRequest: Codable {
    let ingredients: [String]
    let topN: Int

    enum CodingKeys: String, CodingKey {
        case ingredients
        case topN = "top_n"
    }
}

func fetchRecommendations(ingredients: [String]) async throws -> [Recipe] {
    guard let url = URL(string: "http://YOUR_LOCAL_IP:8000/recommend") else {
        throw URLError(.badURL)
    }

    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")

    let body = RecommendRequest(ingredients: ingredients, topN: 10)
    request.httpBody = try JSONEncoder().encode(body)

    let (data, response) = try await URLSession.shared.data(for: request)

    guard let httpResponse = response as? HTTPURLResponse,
          httpResponse.statusCode == 200 else {
        throw URLError(.badServerResponse)
    }
    // DEBUG: confirma o que vem realmente do servidor
    print("Raw response:", String(data: data, encoding: .utf8) ?? "nil")

    let decoded = try JSONDecoder().decode([Recipe].self, from: data)
    print("Decoded count:", decoded.count)
    

    return try JSONDecoder().decode([Recipe].self, from: data)
}
