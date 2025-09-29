//
//  WeatherViewModel.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Combine
import SwiftUI

final class WeatherViewModel: AsyncViewModel {
    @Published var currentLocation: String = ""
    @Published var weatherData: WeatherData?
    @Published var selectedService: WeatherServiceProvider = .openWeatherMap
    @Published var isLoading: Bool = false
    @Published var error: WeatherError?
    @Published var searchHistory: [String] = []
    @Published var searchResults: [LocationInfo] = []
    @Published var isSearching: Bool = false

    @AppStoreGlobalActor
    override func dispatch() async {
        await store.dispatch(.weather(.setLocation(currentLocation)))
    }

    @MainActor
    override func receiveState(_ state: AppState) {
        let weatherState = state.weather

        currentLocation = weatherState.currentLocation
        weatherData = weatherState.weatherData
        selectedService = weatherState.selectedService
        isLoading = weatherState.isLoading
        error = weatherState.error
        searchHistory = weatherState.searchHistory
        searchResults = weatherState.searchResults
        isSearching = weatherState.isSearching
    }

    func fetchWeather(for location: String) {
        guard !location.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }

        manageTask { [self] in
            await store.dispatch(.weather(.fetchWeather(location)))
        }
    }

    func switchService(to service: WeatherServiceProvider) {
        manageTask { [self] in
            await store.dispatch(.weather(.switchService(service)))
        }
    }

    func clearError() {
        manageTask { [self] in
            await store.dispatch(.weather(.clearError))
        }
    }

    func searchLocations(query: String) {
        guard !query.isEmpty else {
            searchResults = []
            return
        }

        manageTask { [self] in
            await store.dispatch(.weather(.searchLocations(query)))
        }
    }

    func selectLocation(_ location: LocationInfo) {
        currentLocation = location.name
        searchResults = []
        fetchWeather(for: location.name)
    }

    func clearSearchHistory() {
        manageTask { [self] in
            await store.dispatch(.weather(.clearSearchHistory))
        }
    }

    func retryLastSearch() {
        guard !currentLocation.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        fetchWeather(for: currentLocation)
    }
}
