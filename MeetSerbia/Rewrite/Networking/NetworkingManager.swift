import Foundation
import UIKit

final class NetworkService {
    static let shared = NetworkService()

    private let baseURL = "http://ec2-35-159-39-38.eu-central-1.compute.amazonaws.com"

    //#if DEBUG
    private let enableLogging = true
    //#else
    //private let enableLogging = false
    //#endif

    // MARK: - Public API

    func fetch<T: Decodable>(endpoint: String) async throws -> T {
        let request = try makeRequest(endpoint: endpoint, method: "GET")
        logRequest(request)
        let (data, response) = try await URLSession.shared.data(for: request, delegate: nil)
        if !endpoint.contains("pageNumber") {
            logResponse(data, response)
        }
        return try decode(data: data)
    }

    func fetchWithHeaders<T: Decodable>(endpoint: String, headers: [String: String] = [:]) async throws -> T {
        let request = try makeRequest(endpoint: endpoint, method: "GET", headers: headers)
        let (data, response) = try await URLSession.shared.data(for: request, delegate: nil)
        logResponse(data, response)
        return try decode(data: data)
    }

    func post<T: Codable, U: Decodable>(endpoint: String, body: T) async throws -> U {
        let encodedBody = try JSONEncoder().encode(body)
        let request = try makeRequest(endpoint: endpoint, method: "POST", body: encodedBody)
        logRequest(request, body: encodedBody)
        let (data, response) = try await URLSession.shared.data(for: request, delegate: nil)
        logResponse(data, response)
        return try decode(data: data)
    }

    func postWithHeaders<T: Codable, U: Decodable>(endpoint: String, body: T, headers: [String: String]) async throws -> U {
        let encodedBody = try JSONEncoder().encode(body)
        let request = try makeRequest(endpoint: endpoint, method: "POST", headers: headers, body: encodedBody)
        logRequest(request, body: encodedBody)
        let (data, response) = try await URLSession.shared.data(for: request, delegate: nil)
        logResponse(data, response)
        return try decode(data: data)
    }

    func put<T: Codable>(endpoint: String, body: T, headers: [String: String] = [:]) async throws {
        let request = try makeRequest(endpoint: endpoint, method: "PUT", headers: headers, body: try JSONEncoder().encode(body))
        logRequest(request, body: request.httpBody)
        let (_, response) = try await URLSession.shared.data(for: request, delegate: nil)
        logResponse(nil, response)
    }

    func patch(endpoint: String, headers: [String: String] = [:]) async throws {
        let request = try makeRequest(endpoint: endpoint, method: "PATCH", headers: headers)
        logRequest(request)
        let (_, response) = try await URLSession.shared.data(for: request, delegate: nil)
        logResponse(nil, response)
    }

    func delete(endpoint: String, headers: [String: String] = [:]) async throws {
        let request = try makeRequest(endpoint: endpoint, method: "DELETE", headers: headers)
        logRequest(request)
        let (_, response) = try await URLSession.shared.data(for: request, delegate: nil)
        logResponse(nil, response)
    }

    // MARK: - Upload Image

    func uploadImage(imageData: Data, fileName: String, headers: [String: String] = [:]) async throws -> ImageUploadResponse {
        let boundary = "Boundary-\(UUID().uuidString)"
        guard let url = URL(string: "\(baseURL)/images/upload") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        var body = Data()
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileName)\"\r\n")
        body.append("Content-Type: image/jpeg\r\n\r\n")
        body.append(imageData)
        body.append("\r\n")
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"fileName\"\r\n\r\n")
        body.append("\(fileName)\r\n")
        body.append("--\(boundary)--\r\n")

        request.httpBody = body
        logRequest(request, body: body)

        let (data, response) = try await URLSession.shared.data(for: request, delegate: nil)
        logResponse(data, response)

        return try decode(data: data)
    }

    // MARK: - Download Images

    func downloadImage(from url: String, completion: @escaping (UIImage?, Error?) -> Void) {
        guard let encodedPath = url.codeImagePath(),
              let fullURL = URL(string: baseURL + "/images/" + encodedPath) else {
            completion(nil, URLError(.badURL))
            return
        }

        URLSession.shared.dataTask(with: fullURL) { data, _, error in
            DispatchQueue.main.async {
                if let error = error {
                    completion(nil, error)
                } else if let data = data, let image = UIImage(data: data) {
                    completion(image, nil)
                } else {
                    completion(nil, URLError(.cannotDecodeRawData))
                }
            }
        }.resume()
    }

    func downloadImages(from urls: [String], completion: @escaping ([UIImage]?, Error?) -> Void) {
        var images: [UIImage] = []
        let group = DispatchGroup()

        for urlString in urls {
            guard let encoded = urlString.codeImagePath(),
                  let url = URL(string: baseURL + "/images/" + encoded) else {
                completion(nil, URLError(.badURL))
                return
            }

            group.enter()
            URLSession.shared.dataTask(with: url) { data, _, _ in
                if let data = data, let image = UIImage(data: data) {
                    images.append(image)
                }
                group.leave()
            }.resume()
        }

        group.notify(queue: .main) {
            completion(images.isEmpty ? nil : images, nil)
        }
    }

    // MARK: - Helpers

    func authorizedHeaders() -> [String: String] {
        return ["Authorization": "Bearer \(UserDefaultsManager.token)"]
    }

    private func makeRequest(endpoint: String, method: String, headers: [String: String] = [:], body: Data? = nil) throws -> URLRequest {
        guard let url = URL(string: "\(baseURL)\(endpoint)") else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = method
        if method != "GET" {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }

        request.httpBody = body
        return request
    }

    private func logRequest(_ request: URLRequest, body: Data? = nil) {
        guard enableLogging else { return }
        print("➡️ [\(request.httpMethod ?? "")] \(request.url?.absoluteString ?? "")")
        if let headers = request.allHTTPHeaderFields {
            print("📋 Headers: \(headers)")
        }
        if let body = body, let json = String(data: body, encoding: .utf8) {
            print("📦 Body: \(json)")
        }
    }

    private func logResponse(_ data: Data?, _ response: URLResponse?) {
        guard enableLogging else { return }
        if let httpResponse = response as? HTTPURLResponse {
            print("✅ Response Status: \(httpResponse.statusCode)")
            print("📥 Headers: \(httpResponse.allHeaderFields)")
        }
        if let data = data, let string = String(data: data, encoding: .utf8) {
            print("📄 Response: \(string)")
        }
    }

    private func decode<T: Decodable>(data: Data) throws -> T {
        return try JSONDecoder().decode(T.self, from: data)
    }
    
    // MARK: - 🔐 Auth Endpoints

    func getUser(id: String) async throws -> UserModel {
        try await fetchWithHeaders(endpoint: "/users/\(id)", headers: authorizedHeaders())
    }

    // MARK: - 📍 Location Endpoints

    func getAllLocalities() async throws -> [Locality] {
        try await fetch(endpoint: "/locations?pageSize=20000&pageNumber=1")
    }

    func getLocality(id: String) async throws -> Locality {
        try await fetch(endpoint: "/locations/\(id)")
    }

    func getFavouriteLocalities(userId: String) async throws -> [Locality] {
        try await fetch(endpoint: "/users/\(userId)/favourites/localities")
    }

    func saveFavouriteLocation(locationId: String) async throws {
        try await patch(endpoint: "/users/locations/save/\(locationId)", headers: authorizedHeaders())
    }

    func removeFavouriteLocation(locationId: String) async throws {
        try await delete(endpoint: "/users/locations/save/\(locationId)", headers: authorizedHeaders())
    }

    func removeFromFavourites(userId: String, localityId: String) async throws {
        try await delete(endpoint: "/users/\(userId)/favourites/localities/\(localityId)", headers: authorizedHeaders())
    }

    // MARK: - 🛣 Route Endpoints

//    func getFavouriteRoutes(userId: String) async throws -> [CustomRoute] {
//        try await fetch(endpoint: "/users/\(userId)/favourites/routes")
//    }

    func saveRoute(route: SavedRoute) async throws {
        let _: EmptyResponse = try await postWithHeaders(endpoint: "/routes", body: route, headers: authorizedHeaders())
    }

    func updateRoute(userId: String, route: SavedRoute, routeID: String) async throws {
        try await put(endpoint: "/users/\(userId)/favourites/routes\(routeID)", body: route, headers: authorizedHeaders())
    }

    func removeFavouriteRoute(routeId: String) async throws {
        try await delete(endpoint: "/users/routes/save/\(routeId)", headers: authorizedHeaders())
    }

    func removeFromFavouriteRoutes(userId: String, routeId: String) async throws {
        try await delete(endpoint: "/users/\(userId)/favourites/routes/\(routeId)", headers: authorizedHeaders())
    }

    // MARK: - 🧠 Memory Endpoints

    func getMemories() async throws -> [MemoryModel] {
        try await fetchWithHeaders(endpoint: "/users/memories", headers: authorizedHeaders())
    }

    func createMemory(_ memory: MemoryModel) async throws {
        let _: EmptyResponse = try await postWithHeaders(endpoint: "/users/memories", body: memory, headers: authorizedHeaders())
    }

    // MARK: - 🛣 Toll Endpoints

    func getTolls() async throws -> [Toll] {
        try await fetch(endpoint: "/tolls?pageSize=100&pageNumber=1")
    }
    
    // MARK: - Predefined Routes
    
    func getPredefinedRoutes(
        pageNumber: Int = 1,
        pageSize: Int = 1000
    ) async throws -> [MeetSerbiaRoute] {
        try await fetch(
            endpoint: "/predefined-routes?pageNumber=\(pageNumber)&pageSize=\(pageSize)"
        )
    }
    
    // MARK: - Chat
    
    func sendChatMessage(_ request: ChatMessageDTO) async throws -> ChatResponseDTO {
        try await post(endpoint: "/rag/chat", body: request)
    }
    
    func requestSummarization(_ request: ChatSummarizationDTO) async throws -> ChatSummarizationResponseDTO {
        try await post(endpoint: "/rag/routes/suggest/summarize", body: request)
    }

    func suggestRoutes(_ request: RouteSuggestRequestDTO) async throws -> RouteSuggestResponseDTO {
        try await post(endpoint: "/rag/routes/suggest", body: request)
    }
}

struct EmptyResponse: Codable {}
