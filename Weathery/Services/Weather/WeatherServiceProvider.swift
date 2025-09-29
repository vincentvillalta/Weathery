//
//  WeatherServiceProvider.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum WeatherServiceProvider: String, Codable, CaseIterable {
    case openWeatherMap = "OpenWeatherMap"
    case appleWeatherKit = "AppleWeatherKit"

    var displayName: String {
        switch self {
        case .openWeatherMap:
            return "OpenWeatherMap"
        case .appleWeatherKit:
            return "Apple WeatherKit"
        }
    }
}
