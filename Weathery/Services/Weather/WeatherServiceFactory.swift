//
//  WeatherServiceFactory.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

final class WeatherServiceFactory {
    static func createService(for provider: WeatherServiceProvider) -> WeatherServiceProtocol {
        switch provider {
            case .openWeatherMap:
                guard let networkClient = ServiceContainer.resolve(NetworkClientProtocol.self) else {
                    fatalError()
                }
                let apiKey = Constants.openWeatherMapAPIKey
                return OpenWeatherMapService(apiKey: apiKey, networkClient: networkClient)
            case .appleWeatherKit:
                let geocodingService = GeocodingService()
                return AppleWeatherKitService(geocodingService: geocodingService)
        }
    }
}
