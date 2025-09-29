//
//  SheetId.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

enum SheetId: Identifiable, Equatable {
    case weatherSettings
    case serviceSelection
    case locationSearch
    case searchHistory
    case errorDetails(WeatherError)
    case locationPermission

    var id: String {
        switch self {
        case .weatherSettings:
            return "weather-settings"
        case .serviceSelection:
            return "service-selection"
        case .locationSearch:
            return "location-search"
        case .searchHistory:
            return "search-history"
        case .errorDetails:
            return "error-details"
        case .locationPermission:
            return "location-permission"
        }
    }
}
