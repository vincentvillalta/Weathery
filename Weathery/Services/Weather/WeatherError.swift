//
//  WeatherError.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum WeatherError: Error, Equatable {
    case invalidLocation(String)
    case serviceUnavailable(WeatherServiceProvider)
    case apiError(String, WeatherServiceProvider)
    case networkError(String)
    case dataParsingError(String)
    case rateLimitExceeded(WeatherServiceProvider)
    case unknown(String)

    var localizedDescription: String {
        switch self {
        case .invalidLocation(let location):
            return "Invalid location: \(location)"
        case .serviceUnavailable(let service):
            return "\(service.displayName) service is unavailable"
        case .apiError(let message, let service):
            return "\(service.displayName) API error: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .dataParsingError(let message):
            return "Data parsing error: \(message)"
        case .rateLimitExceeded(let service):
            return "\(service.displayName) rate limit exceeded"
        case .unknown(let message):
            return "Unknown error: \(message)"
        }
    }
}
