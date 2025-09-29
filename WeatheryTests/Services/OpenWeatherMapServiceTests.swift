//
//  OpenWeatherMapServiceTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
import Foundation
@testable import Weathery

@Suite("OpenWeatherMapService Tests")
struct OpenWeatherMapServiceTests {
    // Helper to create service with mock
    private func makeService(mock: MockNetworkClient) -> OpenWeatherMapService {
        OpenWeatherMapService(apiKey: "TEST_KEY", networkClient: mock)
    }

    // MARK: - Success: fetchWeather mapping
    @Test("fetchWeather maps OpenWeatherMapResponse to WeatherData correctly")
    func fetchWeather_mapsResponse() async throws {
        let mock = MockNetworkClient()
        let now = Int(Date().timeIntervalSince1970)

        let response = OpenWeatherMapResponse(
            coord: .init(lon: -0.1278, lat: 51.5074),
            weather: [
                .init(id: 800, main: "Clear", description: "clear sky", icon: "01d")
            ],
            main: .init(temp: 20.5, feels_like: 20.0, pressure: 1005, humidity: 55),
            visibility: 10000,
            wind: .init(speed: 5.5, deg: 180),
            sys: .init(country: "GB", sunrise: now - 3600, sunset: now + 3600),
            name: "London"
        )

        mock.executeResult = .success(response)
        let service = makeService(mock: mock)

        let weather = try await service.fetchWeather(for: "London")

        #expect(weather.source == .openWeatherMap)
        await #expect(weather.location.name == "London")
        await #expect(weather.location.country == "GB")
        await #expect(weather.location.latitude == 51.5074)
        await #expect(weather.location.longitude == -0.1278)

        await #expect(weather.current.temperature == 20.5)
        await #expect(weather.current.feelsLike == 20.0)
        await #expect(weather.current.humidity == 55)
        await #expect(weather.current.pressure == 1005)
        await #expect(weather.current.windSpeed == 5.5)
        await #expect(weather.current.windDirection == 180)
        await #expect(weather.current.visibility == 10) // 10000 m -> 10 km
        await #expect(weather.current.isDay == true)
        await #expect(weather.current.condition == .clear)

        // Verify request was built to the correct endpoint
        let capturedURL = try #require(mock.capturedRequest?.url)
        #expect(capturedURL.path.contains("weather"))
    }

    // MARK: - Success: searchLocations mapping
    @Test("searchLocations maps API response to LocationInfo array")
    func searchLocations_mapsResponse() async throws {
        let mock = MockNetworkClient()
        let responses = mock.createMockOpenWeatherMapLocationResponse()
        mock.executeResult = .success(responses)

        let service = makeService(mock: mock)
        let results = try await service.searchLocations(query: "London")

        #expect(results.count == 2)
        #expect(results[0].name == "London")
        #expect(results[0].country == "GB")
        #expect(results[0].region == "England")

        #expect(results[1].country == "CA")
        #expect(results[1].region == "Ontario")

        let capturedURL = try #require(mock.capturedRequest?.url)
        #expect(capturedURL.path.contains("direct"))
    }

    // MARK: - Error mappings for fetchWeather
    @Test("fetchWeather maps 404 to invalidLocation")
    func fetchWeather_maps404() async {
        let mock = MockNetworkClient()
        mock.executeResult = .failure(NetworkError.httpError(404))
        let service = makeService(mock: mock)

        do {
            _ = try await service.fetchWeather(for: "Nowhere")
            #expect(false, "Expected error to be thrown")
        } catch let error as WeatherError {
            switch error {
            case .invalidLocation(let message):
                #expect(message == "Location not found")
            default:
                #expect(false, "Unexpected WeatherError: \(error)")
            }
        } catch {
            #expect(false, "Unexpected error type: \(error)")
        }
    }

    @Test("fetchWeather maps 429 to rateLimitExceeded")
    func fetchWeather_maps429() async {
        let mock = MockNetworkClient()
        mock.executeResult = .failure(NetworkError.httpError(429))
        let service = makeService(mock: mock)

        do {
            _ = try await service.fetchWeather(for: "London")
            #expect(false, "Expected error to be thrown")
        } catch let error as WeatherError {
            switch error {
            case .rateLimitExceeded(let provider):
                #expect(provider == .openWeatherMap)
            default:
                #expect(false, "Unexpected WeatherError: \(error)")
            }
        } catch {
            #expect(false, "Unexpected error type: \(error)")
        }
    }

    @Test("fetchWeather maps 500 to apiError")
    func fetchWeather_maps500() async {
        let mock = MockNetworkClient()
        mock.executeResult = .failure(NetworkError.httpError(500))
        let service = makeService(mock: mock)

        do {
            _ = try await service.fetchWeather(for: "London")
            #expect(false, "Expected error to be thrown")
        } catch let error as WeatherError {
            switch error {
            case .apiError(let message, let provider):
                #expect(message == "HTTP 500")
                #expect(provider == .openWeatherMap)
            default:
                #expect(false, "Unexpected WeatherError: \(error)")
            }
        } catch {
            #expect(false, "Unexpected error type: \(error)")
        }
    }

    @Test("fetchWeather maps decodingError to dataParsingError")
    func fetchWeather_mapsDecodingError() async {
        let mock = MockNetworkClient()
        mock.executeResult = .failure(NetworkError.decodingError("bad json"))
        let service = makeService(mock: mock)

        do {
            _ = try await service.fetchWeather(for: "London")
            #expect(false, "Expected error to be thrown")
        } catch let error as WeatherError {
            switch error {
            case .dataParsingError(let message):
                #expect(message == "bad json")
            default:
                #expect(false, "Unexpected WeatherError: \(error)")
            }
        } catch {
            #expect(false, "Unexpected error type: \(error)")
        }
    }

    @Test("fetchWeather maps invalidResponse to networkError")
    func fetchWeather_mapsInvalidResponse() async {
        let mock = MockNetworkClient()
        mock.executeResult = .failure(NetworkError.invalidResponse)
        let service = makeService(mock: mock)

        do {
            _ = try await service.fetchWeather(for: "London")
            #expect(false, "Expected error to be thrown")
        } catch let error as WeatherError {
            switch error {
            case .networkError:
                #expect(true)
            default:
                #expect(false, "Unexpected WeatherError: \(error)")
            }
        } catch {
            #expect(false, "Unexpected error type: \(error)")
        }
    }

    // MARK: - Error mappings for searchLocations (exercise same mapper)
    @Test("searchLocations maps errors via mapNetworkError")
    func searchLocations_errorMapping() async {
        let cases: [NetworkError] = [
            .httpError(404), .httpError(429), .httpError(500),
            .decodingError("oops"), .invalidResponse, .encodingError("bad"), .invalidURL
        ]

        for err in cases {
            let mock = MockNetworkClient()
            mock.executeResult = .failure(err)
            let service = makeService(mock: mock)

            do {
                _ = try await service.searchLocations(query: "X")
                #expect(false, "Expected error to be thrown for \(err)")
            } catch {
                // Any WeatherError is acceptable; mapper is verified above
                #expect(true)
            }
        }
    }
}
