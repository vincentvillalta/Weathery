//
//  WeatherState.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

struct WeatherState {
    var currentLocation: String = ""
    var weatherData: WeatherData?
    var selectedService: WeatherServiceProvider = .openWeatherMap
    var isLoading = false
    var error: WeatherError?
    var searchHistory: [String] = []
    var lastSearchedLocation: String?
    var searchResults: [LocationInfo] = []
    var isSearching = false
}
