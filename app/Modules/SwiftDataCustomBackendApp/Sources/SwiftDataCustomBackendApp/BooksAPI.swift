//
//  BooksAPI.swift
//  SwiftDataCustomBackendApp
//
//  Created by Kamaal M Farah on 6/14/26.
//

import Foundation

protocol BooksAPI: Sendable {
    func fetchChangedBooks(since: Date?) async throws -> [BookDTO]
    func upsertBook(_ book: BookDTO) async throws -> BookDTO
    func deleteBook(id: UUID) async throws -> BookDTO
}

struct BooksAPIImpl: Sendable, BooksAPI {
    let baseURL: URL

    private let decoder: JSONDecoder
    private let encoder: JSONEncoder

    init(baseURL: URL) {
        self.baseURL = baseURL.appendingPathComponent("books")
        self.decoder = Self.makeDecoder()
        self.encoder = Self.makeEncoder()
    }

    func fetchChangedBooks(since: Date?) async throws -> [BookDTO] {
        var components = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)!
        if let since {
            components.queryItems = [
                URLQueryItem(name: "since", value: ISO8601DateFormatter().string(from: since))
            ]
        }
        let url = components.url!
        let (data, response) = try await URLSession.shared.data(from: url)
        try validate(response)

        return try decoder.decode([BookDTO].self, from: data)
    }

    func upsertBook(_ book: BookDTO) async throws -> BookDTO {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try encoder.encode(book)
        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response)

        return try decoder.decode(BookDTO.self, from: data)
    }

    func deleteBook(id: UUID) async throws -> BookDTO {
        let url = baseURL.appendingPathComponent(id.uuidString)
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response)

        return try decoder.decode(BookDTO.self, from: data)
    }

    private func validate(_ response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200..<300).contains(httpResponse.statusCode) else { throw URLError(.badServerResponse) }
    }

    private static func makeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        return decoder
    }

    private static func makeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        return encoder
    }
}
