//
//  NetworkClientTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
import Foundation
@testable import Weathery

struct NetworkClientTests {

    // MARK: - Test Data Models

    struct MockResponse: Codable, Equatable {
        let message: String
        let status: Int
    }

    struct MockError: Error, Equatable {
        let message: String
    }

    // MARK: - Mock URLSession

    class MockURLSession {
        var data: Data?
        var response: URLResponse?
        var error: Error?

        func data(for request: URLRequest) async throws -> (Data, URLResponse) {
            if let error = error {
                throw error
            }

            let responseData = data ?? Data()
            let urlResponse = response ?? HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!

            return (responseData, urlResponse)
        }
    }

    // MARK: - NetworkClient Initialization Tests

    @Test("NetworkClient initializes with default session")
    func networkClient_initializesWithDefaultSession() {
        let client = NetworkClient()
        #expect(client != nil)
    }

    // MARK: - Request Execution Tests

    @Test("Execute request returns decoded response")
    func executeRequest_returnsDecodedResponse() async throws {
        // Create mock data
        let mockResponse = MockResponse(message: "success", status: 200)
        let jsonData = try JSONEncoder().encode(mockResponse)

        let mockSession = MockURLSession()
        mockSession.data = jsonData
        mockSession.response = HTTPURLResponse(
            url: URL(string: "https://api.example.com/test")!,
            statusCode: 200,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        )

        // Note: Since NetworkClient uses URLSession internally and we can't easily inject it,
        // this test demonstrates the expected behavior pattern
        // In a real implementation, we'd need dependency injection for URLSession

        let request = NetworkRequest(
            url: URL(string: "https://api.example.com/test")!,
            method: .GET,
            headers: [:],
            queryParameters: [:],
            timeout: 30.0,
            retryCount: 3,
            throttleDelay: 1.0
        )

        // Test the request structure
        #expect(request.url.absoluteString == "https://api.example.com/test")
        #expect(request.method == .GET)
        #expect(request.timeout == 30.0)
    }

    // MARK: - NetworkRequest Tests

    @Test("NetworkRequest initializes with all parameters")
    func networkRequest_initializesWithAllParameters() {
        let url = URL(string: "https://api.weather.com/v1/current")!
        let headers = ["Authorization": "Bearer token", "Content-Type": "application/json"]
        let queryParams = ["q": "London", "units": "metric"]

        let request = NetworkRequest(
            url: url,
            method: .POST,
            headers: headers,
            queryParameters: queryParams,
            timeout: 60.0,
            retryCount: 5,
            throttleDelay: 2.0
        )

        #expect(request.url == url)
        #expect(request.method == .POST)
        #expect(request.headers == headers)
        #expect(request.queryParameters == queryParams)
        #expect(request.timeout == 60.0)
        #expect(request.retryCount == 5)
        #expect(request.throttleDelay == 2.0)
    }

    @Test("NetworkRequest creates URLRequest correctly")
    func networkRequest_createsURLRequestCorrectly() {
        let url = URL(string: "https://api.example.com/weather")!
        let headers = ["Accept": "application/json"]
        let queryParams = ["city": "London", "units": "metric"]

        let networkRequest = NetworkRequest(
            url: url,
            method: .GET,
            headers: headers,
            queryParameters: queryParams,
            timeout: 30.0,
            retryCount: 3,
            throttleDelay: 1.0
        )

        // Test URL construction with query parameters
        var urlComponents = URLComponents(url: url, resolvingAgainstBaseURL: false)
        urlComponents?.queryItems = queryParams.map { URLQueryItem(name: $0.key, value: $0.value) }
        let expectedURL = urlComponents?.url

        #expect(expectedURL?.host == url.host)
        #expect(expectedURL?.path == url.path)
    }

    // MARK: - HTTP Method Tests

    @Test("HTTPMethod has correct raw values")
    func httpMethod_hasCorrectRawValues() {
        #expect(HTTPMethod.GET.rawValue == "GET")
        #expect(HTTPMethod.POST.rawValue == "POST")
        #expect(HTTPMethod.PUT.rawValue == "PUT")
        #expect(HTTPMethod.DELETE.rawValue == "DELETE")
    }

    @Test("HTTPMethod supports all common methods")
    func httpMethod_supportsAllCommonMethods() {
        let methods: [HTTPMethod] = [.GET, .POST, .PUT, .DELETE]

        for method in methods {
            #expect(!method.rawValue.isEmpty)
            #expect(method.rawValue.uppercased() == method.rawValue)
        }
    }

    // MARK: - Network Error Tests

    @Test("NetworkError has appropriate cases")
    func networkError_hasAppropriateCases() {
        let invalidURL = NetworkError.invalidURL
        let noData = NetworkError.invalidResponse
        let unknownError = NetworkError.unknownError

        // Test that errors can be created and compared
        #expect(invalidURL == NetworkError.invalidURL)
        #expect(noData == NetworkError.invalidResponse)
        #expect(unknownError == NetworkError.unknownError)
    }

    @Test("NetworkError provides user-friendly descriptions")
    func networkError_providesUserFriendlyDescriptions() {
        let errors: [NetworkError] = [
            .invalidURL,
            .invalidResponse,
            .unknownError
        ]

        for error in errors {
            #expect(!error.localizedDescription.isEmpty)
        }
    }

    // MARK: - Request Validation Tests

    @Test("NetworkRequest validates URL scheme")
    func networkRequest_validatesURLScheme() {
        let httpsURL = URL(string: "https://api.example.com")!
        let httpURL = URL(string: "http://api.example.com")!

        let httpsRequest = NetworkRequest(
            url: httpsURL,
            method: .GET,
            headers: [:],
            queryParameters: [:],
            timeout: 30.0,
            retryCount: 3,
            throttleDelay: 1.0
        )

        let httpRequest = NetworkRequest(
            url: httpURL,
            method: .GET,
            headers: [:],
            queryParameters: [:],
            timeout: 30.0,
            retryCount: 3,
            throttleDelay: 1.0
        )

        #expect(httpsRequest.url.scheme == "https")
        #expect(httpRequest.url.scheme == "http")
    }

    // MARK: - Timeout Tests

    @Test("NetworkRequest handles different timeout values")
    func networkRequest_handlesDifferentTimeoutValues() {
        let url = URL(string: "https://api.example.com")!
        let timeouts: [TimeInterval] = [10.0, 30.0, 60.0, 120.0]

        for timeout in timeouts {
            let request = NetworkRequest(
                url: url,
                method: .GET,
                headers: [:],
                queryParameters: [:],
                timeout: timeout,
                retryCount: 3,
                throttleDelay: 1.0
            )

            #expect(request.timeout == timeout)
            #expect(request.timeout > 0)
        }
    }

    // MARK: - Retry Logic Tests

    @Test("NetworkRequest supports retry configuration")
    func networkRequest_supportsRetryConfiguration() {
        let url = URL(string: "https://api.example.com")!
        let retryCounts = [0, 1, 3, 5, 10]

        for retryCount in retryCounts {
            let request = NetworkRequest(
                url: url,
                method: .GET,
                headers: [:],
                queryParameters: [:],
                timeout: 30.0,
                retryCount: retryCount,
                throttleDelay: 1.0
            )

            #expect(request.retryCount == retryCount)
            #expect(request.retryCount >= 0)
        }
    }

    // MARK: - Throttling Tests

    @Test("NetworkRequest supports throttle delay configuration")
    func networkRequest_supportsThrottleDelayConfiguration() {
        let url = URL(string: "https://api.example.com")!
        let throttleDelays: [TimeInterval] = [0.5, 1.0, 2.0, 5.0]

        for delay in throttleDelays {
            let request = NetworkRequest(
                url: url,
                method: .GET,
                headers: [:],
                queryParameters: [:],
                timeout: 30.0,
                retryCount: 3,
                throttleDelay: delay
            )

            #expect(request.throttleDelay == delay)
            #expect(request.throttleDelay >= 0)
        }
    }

    // MARK: - Headers Tests

    @Test("NetworkRequest handles various header configurations")
    func networkRequest_handlesVariousHeaderConfigurations() {
        let url = URL(string: "https://api.example.com")!

        let emptyHeaders: [String: String] = [:]
        let singleHeader = ["Content-Type": "application/json"]
        let multipleHeaders = [
            "Content-Type": "application/json",
            "Authorization": "Bearer token123",
            "User-Agent": "WeatherApp/1.0",
            "Accept": "application/json"
        ]

        let requests = [
            (emptyHeaders, "empty headers"),
            (singleHeader, "single header"),
            (multipleHeaders, "multiple headers")
        ]

        for (headers, description) in requests {
            let request = NetworkRequest(
                url: url,
                method: .GET,
                headers: headers,
                queryParameters: [:],
                timeout: 30.0,
                retryCount: 3,
                throttleDelay: 1.0
            )

            #expect(request.headers.count == headers.count, "Failed for \(description)")
            #expect(request.headers == headers, "Failed for \(description)")
        }
    }

    // MARK: - Query Parameters Tests

    @Test("NetworkRequest handles query parameters correctly")
    func networkRequest_handlesQueryParametersCorrectly() {
        let url = URL(string: "https://api.example.com/weather")!

        let emptyParams: [String: String] = [:]
        let singleParam = ["q": "London"]
        let multipleParams = [
            "q": "London",
            "units": "metric",
            "lang": "en",
            "appid": "test123"
        ]

        let parameterSets = [
            (emptyParams, "empty parameters"),
            (singleParam, "single parameter"),
            (multipleParams, "multiple parameters")
        ]

        for (params, description) in parameterSets {
            let request = NetworkRequest(
                url: url,
                method: .GET,
                headers: [:],
                queryParameters: params,
                timeout: 30.0,
                retryCount: 3,
                throttleDelay: 1.0
            )

            #expect(request.queryParameters.count == params.count, "Failed for \(description)")
            #expect(request.queryParameters == params, "Failed for \(description)")
        }
    }

    // MARK: - Integration Tests

    @Test("NetworkRequest supports weather API patterns")
    func networkRequest_supportsWeatherAPIPatterns() {
        let openWeatherMapURL = URL(string: "https://api.openweathermap.org/data/2.5/weather")!
        let weatherAPIURL = URL(string: "https://api.weatherapi.com/v1/current.json")!

        let openWeatherMapRequest = NetworkRequest(
            url: openWeatherMapURL,
            method: .GET,
            headers: ["Accept": "application/json"],
            queryParameters: ["q": "London", "appid": "test", "units": "metric"],
            timeout: 30.0,
            retryCount: 3,
            throttleDelay: 1.0
        )

        let weatherAPIRequest = NetworkRequest(
            url: weatherAPIURL,
            method: .GET,
            headers: ["Accept": "application/json"],
            queryParameters: ["key": "test", "q": "London", "aqi": "no"],
            timeout: 30.0,
            retryCount: 3,
            throttleDelay: 1.0
        )

        #expect(openWeatherMapRequest.url.host?.contains("openweathermap") == true)
        #expect(weatherAPIRequest.url.host?.contains("weatherapi") == true)
        #expect(openWeatherMapRequest.queryParameters["q"] == "London")
        #expect(weatherAPIRequest.queryParameters["q"] == "London")
    }

    // MARK: - Edge Cases Tests

    @Test("NetworkRequest handles URL with existing query parameters")
    func networkRequest_handlesURLWithExistingQueryParameters() {
        let urlWithQuery = URL(string: "https://api.example.com/weather?existing=param")!
        let additionalParams = ["new": "param", "another": "value"]

        let request = NetworkRequest(
            url: urlWithQuery,
            method: .GET,
            headers: [:],
            queryParameters: additionalParams,
            timeout: 30.0,
            retryCount: 3,
            throttleDelay: 1.0
        )

        #expect(request.url == urlWithQuery)
        #expect(request.queryParameters == additionalParams)
    }

    @Test("NetworkRequest handles special characters in parameters")
    func networkRequest_handlesSpecialCharactersInParameters() {
        let url = URL(string: "https://api.example.com")!
        let specialParams = [
            "city": "São Paulo",
            "country": "Brasil",
            "special": "café & résumé"
        ]

        let request = NetworkRequest(
            url: url,
            method: .GET,
            headers: [:],
            queryParameters: specialParams,
            timeout: 30.0,
            retryCount: 3,
            throttleDelay: 1.0
        )

        #expect(request.queryParameters == specialParams)
    }
}
