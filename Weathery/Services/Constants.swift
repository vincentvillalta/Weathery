//
//  ConfigService.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum Constants {
    static var openWeatherMapAPIKey: String {
        return Bundle.main.object(forInfoDictionaryKey: "OPENWEATHERMAP_API_KEY") as? String ?? ""
    }

    static var isDebugMode: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    static var requestTimeout: TimeInterval {
        return 10.0
    }

    static var maxRetryCount: Int {
        return 3
    }
}
