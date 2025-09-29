//
//  AppSheet.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

enum AppSheet: Identifiable, Equatable {
    case weatherSettings
    case searchHistory
    case errorDetails(WeatherError)

    var id: String {
        switch self {
        case .weatherSettings:
            return "weatherSettings"
        case .searchHistory:
            return "searchHistory"
        case .errorDetails:
            return "errorDetails"
        }
    }
}
