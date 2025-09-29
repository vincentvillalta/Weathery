//
//  OpenWeatherMapService.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

final class OpenWeatherMapService: WeatherServiceProtocol {
    let provider: WeatherServiceProvider = .openWeatherMap

    private let apiKey: String
    private let baseURL = "https://api.openweathermap.org/data/2.5"
    private let networkClient: NetworkClientProtocol

    init(apiKey: String, networkClient: NetworkClientProtocol) {
        self.apiKey = apiKey
        self.networkClient = networkClient
    }

    func fetchWeather(for location: String) async throws -> WeatherData {
        guard let url = URL(string: baseURL) else {
            throw WeatherError.apiError("Invalid base URL", .openWeatherMap)
        }

        let request = NetworkRequest(
            url: url.appendingPathComponent("weather"),
            queryParameters: [
                "q": location,
                "appid": apiKey,
                "units": "metric"
            ]
        )

        do {
            let response = try await networkClient.execute(request, responseType: OpenWeatherMapResponse.self)
            return mapToWeatherData(response)
        } catch let error as NetworkError {
            throw mapNetworkError(error)
        }
    }

    func searchLocations(query: String) async throws -> [LocationInfo] {
        guard let url = URL(string: "https://api.openweathermap.org/geo/1.0") else {
            throw WeatherError.apiError("Invalid geocoding URL", .openWeatherMap)
        }

        let request = NetworkRequest(
            url: url.appendingPathComponent("direct"),
            queryParameters: [
                "q": query,
                "limit": "5",
                "appid": apiKey
            ]
        )

        do {
            let response = try await networkClient.execute(request, responseType: [OpenWeatherMapLocationResponse].self)
            return response.map(mapToLocationInfo)
        } catch let error as NetworkError {
            throw mapNetworkError(error)
        }
    }

    private func mapToWeatherData(_ response: OpenWeatherMapResponse) -> WeatherData {
        let location = LocationInfo(
            name: response.name,
            country: response.sys.country,
            region: nil,
            latitude: response.coord.lat,
            longitude: response.coord.lon,
            timezone: nil
        )

        let condition = mapWeatherCondition(response.weather.first?.main ?? "Clear")

        let current = CurrentWeather(
            temperature: response.main.temp,
            feelsLike: response.main.feels_like,
            humidity: response.main.humidity,
            pressure: response.main.pressure,
            windSpeed: response.wind?.speed ?? 0,
            windDirection: response.wind?.deg ?? 0,
            visibility: Double(response.visibility ?? 10000) / 1000,
            uvIndex: 0,
            condition: condition,
            isDay: isDay(sunrise: response.sys.sunrise, sunset: response.sys.sunset)
        )

        return WeatherData(
            location: location,
            current: current,
            forecast: nil,
            source: .openWeatherMap
        )
    }

    private func mapToLocationInfo(_ response: OpenWeatherMapLocationResponse) -> LocationInfo {
        return LocationInfo(
            name: response.name,
            country: response.country,
            region: response.state,
            latitude: response.lat,
            longitude: response.lon,
            timezone: nil
        )
    }

    private func mapWeatherCondition(_ main: String) -> WeatherCondition {
        switch main.lowercased() {
        case "clear":
            return .clear
        case "clouds":
            return .cloudy
        case "rain":
            return .lightRain
        case "drizzle":
            return .lightDrizzle
        case "thunderstorm":
            return .thunderyOutbreaks
        case "snow":
            return .lightSnow
        case "mist", "fog":
            return .fog
        default:
            return .clear
        }
    }

    private func isDay(sunrise: Int, sunset: Int) -> Bool {
        let now = Int(Date().timeIntervalSince1970)
        return now >= sunrise && now <= sunset
    }

    private func mapNetworkError(_ error: NetworkError) -> WeatherError {
        switch error {
        case .httpError(404):
            return .invalidLocation("Location not found")
        case .httpError(429):
            return .rateLimitExceeded(.openWeatherMap)
        case .httpError(let code):
            return .apiError("HTTP \(code)", .openWeatherMap)
        case .decodingError(let message):
            return .dataParsingError(message)
        case .invalidResponse, .unknownError:
            return .networkError(error.localizedDescription)
        case .encodingError(let message):
            return .dataParsingError(message)
        case .invalidURL:
            return .apiError("Invalid URL", .openWeatherMap)
        }
    }
}
