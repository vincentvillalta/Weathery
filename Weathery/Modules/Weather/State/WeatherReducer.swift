//
//  WeatherReducer.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

func weatherReducer(state: inout WeatherState, action: WeatherAction) {
    switch action {
    case .setLocation(let location):
        state.currentLocation = location
        state.error = nil

    case .fetchWeather:
        state.isLoading = true
        state.error = nil

    case .weatherLoaded(let weatherData):
        state.weatherData = weatherData
        state.isLoading = false
        state.error = nil
        state.lastSearchedLocation = weatherData.location.name

    case .weatherError(let error):
        state.error = error
        state.isLoading = false

    case .switchService(let service):
        state.selectedService = service
        state.weatherData = nil
        state.error = nil

    case .setLoading(let isLoading):
        state.isLoading = isLoading

    case .clearError:
        state.error = nil

    case .addToSearchHistory(let location):
        if !state.searchHistory.contains(location) {
            state.searchHistory.insert(location, at: 0)
            if state.searchHistory.count > 10 {
                state.searchHistory = Array(state.searchHistory.prefix(10))
            }
        }

    case .clearSearchHistory:
        state.searchHistory = []

    case .searchLocations:
        state.isSearching = true
        state.error = nil

    case .locationsLoaded(let locations):
        state.searchResults = locations
        state.isSearching = false

    case .locationSearchError(let error):
        state.error = error
        state.isSearching = false
        state.searchResults = []
    }
}
