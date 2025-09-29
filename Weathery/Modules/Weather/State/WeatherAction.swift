//
//  WeatherAction.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum WeatherAction {
    case setLocation(String)
    case fetchWeather(String)
    case weatherLoaded(WeatherData)
    case weatherError(WeatherError)
    case switchService(WeatherServiceProvider)
    case setLoading(Bool)
    case clearError
    case addToSearchHistory(String)
    case clearSearchHistory
    case searchLocations(String)
    case locationsLoaded([LocationInfo])
    case locationSearchError(WeatherError)
}
