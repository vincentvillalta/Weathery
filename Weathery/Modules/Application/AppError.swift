//
//  AppError.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum AppError: Error, Equatable {
    case networkError(String)
    case locationError(String)
    case dataParsingError(String)
    case apiKeyMissing(String)
    case rateLimitExceeded(String)
    case developer(String)
    case unknown(String)

    var localizedDescription: String {
        switch self {
        case .networkError(let message):
            return "Network error: \(message)"
        case .locationError(let message):
            return "Location error: \(message)"
        case .dataParsingError(let message):
            return "Data parsing error: \(message)"
        case .apiKeyMissing(let message):
            return "API key missing: \(message)"
        case .rateLimitExceeded(let message):
            return "Rate limit exceeded: \(message)"
        case .developer(let message):
            return "Developer error: \(message)"
        case .unknown(let message):
            return "Unknown error: \(message)"
        }
    }
}
