//
//  NetworkClient.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

final class NetworkClient: NetworkClientProtocol {
    private let session: URLSession
    private var throttleCache: [String: Date] = [:]

    init(session: URLSession = URLSession.shared) {
        self.session = session
    }

    func execute<T: Decodable>(_ request: NetworkRequest, responseType: T.Type) async throws -> T {
        let finalURL = buildURL(from: request)
        let urlRequest = buildURLRequest(url: finalURL, request: request)

        let cacheKey = "\(request.method.rawValue)-\(finalURL.absoluteString)"
        try await applyThrottle(for: cacheKey, delay: request.throttleDelay)

        return try await executeWithRetry(urlRequest, retryCount: request.retryCount, responseType: responseType)
    }

    func execute<RequestBody: Encodable, T: Decodable>(_ request: NetworkRequest, body: RequestBody, responseType: T.Type) async throws -> T {
        let finalURL = buildURL(from: request)
        var urlRequest = buildURLRequest(url: finalURL, request: request)

        do {
            let encodedBody = try JSONEncoder().encode(body)
            urlRequest.httpBody = encodedBody

            if urlRequest.value(forHTTPHeaderField: "Content-Type") == nil {
                urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
            }
        } catch {
            throw NetworkError.encodingError(error.localizedDescription)
        }

        let cacheKey = "\(request.method.rawValue)-\(finalURL.absoluteString)"
        try await applyThrottle(for: cacheKey, delay: request.throttleDelay)

        return try await executeWithRetry(urlRequest, retryCount: request.retryCount, responseType: responseType)
    }

    private func buildURL(from request: NetworkRequest) -> URL {
        guard !request.queryParameters.isEmpty else {
            return request.url
        }

        var components = URLComponents(url: request.url, resolvingAgainstBaseURL: false)
        let queryItems = request.queryParameters.map { URLQueryItem(name: $0.key, value: $0.value) }

        if components?.queryItems != nil {
            components?.queryItems?.append(contentsOf: queryItems)
        } else {
            components?.queryItems = queryItems
        }

        return components?.url ?? request.url
    }

    private func buildURLRequest(url: URL, request: NetworkRequest) -> URLRequest {
        var urlRequest = URLRequest(url: url)
        urlRequest.httpMethod = request.method.rawValue
        urlRequest.timeoutInterval = request.timeout
        urlRequest.httpBody = request.body

        for (key, value) in request.headers {
            urlRequest.setValue(value, forHTTPHeaderField: key)
        }

        return urlRequest
    }

    private func applyThrottle(for key: String, delay: TimeInterval) async throws {
        if let lastRequestTime = throttleCache[key] {
            let timeSinceLastRequest = Date().timeIntervalSince(lastRequestTime)
            if timeSinceLastRequest < delay {
                let remainingDelay = delay - timeSinceLastRequest
                try await Task.sleep(nanoseconds: UInt64(remainingDelay * 1_000_000_000))
            }
        }
        throttleCache[key] = Date()
    }

    private func executeWithRetry<T: Decodable>(_ request: URLRequest, retryCount: Int, responseType: T.Type) async throws -> T {
        var lastError: Error?

        for attempt in 0...retryCount {
            do {
                let (data, response) = try await session.data(for: request)

                guard let httpResponse = response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse
                }

                guard 200...299 ~= httpResponse.statusCode else {
                    throw NetworkError.httpError(httpResponse.statusCode)
                }

                do {
                    return try JSONDecoder().decode(T.self, from: data)
                } catch {
                    throw NetworkError.decodingError(error.localizedDescription)
                }

            } catch {
                lastError = error
                if attempt < retryCount {
                    let delay = calculateBackoffDelay(for: attempt)
                    try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                }
            }
        }

        throw lastError ?? NetworkError.unknownError
    }

    private func calculateBackoffDelay(for attempt: Int) -> TimeInterval {
        return min(pow(2.0, Double(attempt)), 10.0)
    }
}
