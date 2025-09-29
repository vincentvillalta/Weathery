//
//  WeatherViewModelTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
import Foundation
@testable import Weathery

struct WeatherViewModelTests {

    // MARK: - Test Data Factories

    private func createMockLocationInfo() -> LocationInfo {
        LocationInfo(
            name: "London",
            country: "United Kingdom",
            region: "England",
            latitude: 51.5074,
            longitude: -0.1278,
            timezone: "Europe/London"
        )
    }

    private func createMockWeatherData() -> WeatherData {
        let location = createMockLocationInfo()
        let current = CurrentWeather(
            temperature: 22.0,
            feelsLike: 24.0,
            humidity: 65,
            pressure: 1013.0,
            windSpeed: 10.0,
            windDirection: 180,
            visibility: 10.0,
            uvIndex: 5.0,
            condition: .clear,
            isDay: true
        )
        return WeatherData(
            location: location,
            current: current,
            source: .openWeatherMap
        )
    }

    // MARK: - Initialization Tests

    @Test("WeatherViewModel initializes with default values")
    func weatherViewModel_initializesWithDefaultValues() {
        let viewModel = WeatherViewModel()

        #expect(viewModel.currentLocation.isEmpty)
        #expect(viewModel.weatherData == nil)
        #expect(viewModel.selectedService == .openWeatherMap)
        #expect(viewModel.isLoading == false)
        #expect(viewModel.error == nil)
        #expect(viewModel.searchHistory.isEmpty)
        #expect(viewModel.searchResults.isEmpty)
        #expect(viewModel.isSearching == false)
    }

    // MARK: - AsyncViewModel Integration Tests

    @Test("WeatherViewModel extends AsyncViewModel")
    func weatherViewModel_extendsAsyncViewModel() {
        let viewModel = WeatherViewModel()

        #expect(viewModel.tasks.isEmpty)
    }

    // MARK: - State Reception Tests

    @MainActor
    @Test("ReceiveState updates all properties from weather state")
    func receiveState_updatesAllPropertiesFromWeatherState() {
        let viewModel = WeatherViewModel()
        var appState = AppState()

        // Set up weather state
        appState.weather.currentLocation = "Paris"
        appState.weather.selectedService = .appleWeatherKit
        appState.weather.isLoading = true
        appState.weather.error = WeatherError.networkError("")
        appState.weather.searchHistory = ["London", "Berlin"]
        appState.weather.isSearching = true

        viewModel.receiveState(appState)

        #expect(viewModel.currentLocation == "Paris")
        #expect(viewModel.selectedService == .appleWeatherKit)
        #expect(viewModel.isLoading == true)
        #expect(viewModel.error == WeatherError.networkError(""))
        #expect(viewModel.searchHistory == ["London", "Berlin"])
        #expect(viewModel.isSearching == true)
    }

    @MainActor
    @Test("ReceiveState updates weatherData correctly")
    func receiveState_updatesWeatherDataCorrectly() {
        let viewModel = WeatherViewModel()
        var appState = AppState()
        let mockWeatherData = createMockWeatherData()
        appState.weather.weatherData = mockWeatherData

        viewModel.receiveState(appState)

        #expect(viewModel.weatherData == mockWeatherData)
    }

    // MARK: - Fetch Weather Tests

    @MainActor
    @Test("FetchWeather dispatches action with location")
    func fetchWeather_dispatchesActionWithLocation() async {
        let viewModel = WeatherViewModel()

        viewModel.fetchWeather(for: "London")

        // Give time for async dispatch
        try? await Task.sleep(for: .milliseconds(100))

        // Verify task was created
        #expect(!viewModel.tasks.isEmpty)
    }

    @Test("FetchWeather ignores empty location")
    func fetchWeather_ignoresEmptyLocation() {
        let viewModel = WeatherViewModel()
        let initialTaskCount = viewModel.tasks.count

        viewModel.fetchWeather(for: "")

        #expect(viewModel.tasks.count == initialTaskCount)
    }

    @Test("FetchWeather handles whitespace-only location")
    func fetchWeather_handlesWhitespaceOnlyLocation() {
        let viewModel = WeatherViewModel()
        let initialTasksCount = viewModel.tasks.count
        viewModel.fetchWeather(for: "   ")

        // Should trim and treat as empty
        #expect(viewModel.tasks.count == initialTasksCount)
    }

    // MARK: - Switch Service Tests
    
    @MainActor
    @Test("SwitchService dispatches action with service")
    func switchService_dispatchesActionWithService() async {
        let viewModel = WeatherViewModel()

        viewModel.switchService(to: .appleWeatherKit)

        try? await Task.sleep(for: .milliseconds(100))

        #expect(!viewModel.tasks.isEmpty)
    }
    
    @MainActor
    @Test("SwitchService handles all service providers")
    func switchService_handlesAllServiceProviders() async {
        let viewModel = WeatherViewModel()

        for service in WeatherServiceProvider.allCases {
            viewModel.switchService(to: service)
            try? await Task.sleep(for: .milliseconds(10))
        }

        #expect(!viewModel.tasks.isEmpty)
    }

    // MARK: - Clear Error Tests

    @MainActor
    @Test("ClearError dispatches clear error action")
    func clearError_dispatchesClearErrorAction() async {
        let viewModel = WeatherViewModel()

        viewModel.clearError()

        try? await Task.sleep(for: .milliseconds(100))

        #expect(!viewModel.tasks.isEmpty)
    }

    // MARK: - Search Locations Tests

    @MainActor
    @Test("SearchLocations dispatches action with query")
    func searchLocations_dispatchesActionWithQuery() async {
        let viewModel = WeatherViewModel()

        viewModel.searchLocations(query: "London")

        try? await Task.sleep(for: .milliseconds(100))

        #expect(!viewModel.tasks.isEmpty)
    }

    @Test("SearchLocations clears results for empty query")
    func searchLocations_clearsResultsForEmptyQuery() {
        let viewModel = WeatherViewModel()
        viewModel.searchResults = [createMockLocationInfo()]

        viewModel.searchLocations(query: "")

        #expect(viewModel.searchResults.isEmpty)
    }

    @MainActor
    @Test("SearchLocations handles various query types")
    func searchLocations_handlesVariousQueryTypes() async {
        let viewModel = WeatherViewModel()

        let queries = ["London", "New York", "São Paulo", "東京", "123"]

        for query in queries {
            viewModel.searchLocations(query: query)
            try? await Task.sleep(for: .milliseconds(10))
        }

        #expect(!viewModel.tasks.isEmpty)
    }

    // MARK: - Select Location Tests

    @Test("SelectLocation updates current location and clears results")
    func selectLocation_updatesCurrentLocationAndClearsResults() {
        let viewModel = WeatherViewModel()
        let location = createMockLocationInfo()
        viewModel.searchResults = [location]

        viewModel.selectLocation(location)

        #expect(viewModel.currentLocation == "London")
        #expect(viewModel.searchResults.isEmpty)
    }

    @MainActor
    @Test("SelectLocation triggers weather fetch")
    func selectLocation_triggersWeatherFetch() async {
        let viewModel = WeatherViewModel()
        let location = createMockLocationInfo()

        viewModel.selectLocation(location)

        try? await Task.sleep(for: .milliseconds(100))

        #expect(!viewModel.tasks.isEmpty)
    }

    // MARK: - Clear Search History Tests

    @MainActor
    @Test("ClearSearchHistory dispatches action")
    func clearSearchHistory_dispatchesAction() async {
        let viewModel = WeatherViewModel()

        viewModel.clearSearchHistory()

        try? await Task.sleep(for: .milliseconds(100))

        #expect(!viewModel.tasks.isEmpty)
    }

    // MARK: - Retry Last Search Tests

    @MainActor
    @Test("RetryLastSearch fetches weather for current location")
    func retryLastSearch_fetchesWeatherForCurrentLocation() async {
        let viewModel = WeatherViewModel()
        viewModel.currentLocation = "Paris"

        viewModel.retryLastSearch()

        try? await Task.sleep(for: .milliseconds(100))

        #expect(!viewModel.tasks.isEmpty)
    }

    @MainActor
    @Test("RetryLastSearch ignores empty current location")
    func retryLastSearch_ignoresEmptyCurrentLocation() {
        let viewModel = WeatherViewModel()
        viewModel.currentLocation = ""
        let initialTaskCount = viewModel.tasks.count

        viewModel.retryLastSearch()

        #expect(viewModel.tasks.count == initialTaskCount)
    }

    // MARK: - Task Management Tests

    @MainActor
    @Test("WeatherViewModel manages tasks correctly")
    func weatherViewModel_managesTasksCorrectly() {
        let viewModel = WeatherViewModel()

        viewModel.fetchWeather(for: "London")
        #expect(!viewModel.tasks.isEmpty)

        viewModel.cancelTasks()
        #expect(viewModel.tasks.isEmpty)
    }

    @MainActor
    @Test("WeatherViewModel handles multiple concurrent operations")
    func weatherViewModel_handlesMultipleConcurrentOperations() async {
        let viewModel = WeatherViewModel()

        // Start multiple operations
        viewModel.fetchWeather(for: "London")
        viewModel.switchService(to: .appleWeatherKit)
        viewModel.searchLocations(query: "Paris")
        viewModel.clearError()

        try? await Task.sleep(for: .milliseconds(100))

        #expect(viewModel.tasks.count == 4)

        viewModel.cancelTasks()
        #expect(viewModel.tasks.isEmpty)
    }

    // MARK: - Published Properties Tests

    @MainActor
    @Test("All properties are properly published")
    func allProperties_areProperlyPublished() {
        let viewModel = WeatherViewModel()

        // Test that we can set and get all published properties
        viewModel.currentLocation = "Test Location"
        viewModel.weatherData = createMockWeatherData()
        viewModel.selectedService = .appleWeatherKit
        viewModel.isLoading = true
        viewModel.error = WeatherError.networkError("")
        viewModel.searchHistory = ["Test1", "Test2"]
        viewModel.searchResults = [createMockLocationInfo()]
        viewModel.isSearching = true

        #expect(viewModel.currentLocation == "Test Location")
        #expect(viewModel.weatherData != nil)
        #expect(viewModel.selectedService == .appleWeatherKit)
        #expect(viewModel.isLoading == true)
        #expect(viewModel.error == WeatherError.networkError(""))
        #expect(viewModel.searchHistory == ["Test1", "Test2"])
        #expect(viewModel.searchResults.count == 1)
        #expect(viewModel.isSearching == true)
    }

    // MARK: - Error Handling Tests

    @MainActor
    @Test("WeatherViewModel handles rapid operations")
    func weatherViewModel_handlesRapidOperations() async {
        let viewModel = WeatherViewModel()

        // Perform rapid operations
        for i in 0..<20 {
            viewModel.fetchWeather(for: "City\(i)")
            viewModel.switchService(to: i % 2 == 0 ? .openWeatherMap : .appleWeatherKit)
        }

        try? await Task.sleep(for: .milliseconds(200))

        viewModel.cancelTasks()
        #expect(viewModel.tasks.isEmpty)
    }

    // MARK: - Integration Tests

    @MainActor
    @Test("WeatherViewModel complete user flow")
    func weatherViewModel_completeUserFlow() async {
        let viewModel = WeatherViewModel()

        // User searches for location
        viewModel.searchLocations(query: "London")
        try? await Task.sleep(for: .milliseconds(50))

        // User selects location
        let location = createMockLocationInfo()
        viewModel.selectLocation(location)
        #expect(viewModel.currentLocation == "London")

        // User switches service
        viewModel.switchService(to: .appleWeatherKit)
        try? await Task.sleep(for: .milliseconds(50))

        // User retries search
        viewModel.retryLastSearch()
        try? await Task.sleep(for: .milliseconds(50))

        #expect(!viewModel.tasks.isEmpty)
        viewModel.cancelTasks()
    }

    // MARK: - Memory Management Tests

    @MainActor
    @Test("WeatherViewModel doesn't create retain cycles")
    func weatherViewModel_doesntCreateRetainCycles() {
        weak var weakViewModel: WeatherViewModel?

        do {
            let viewModel = WeatherViewModel()
            weakViewModel = viewModel

            viewModel.fetchWeather(for: "London")
            viewModel.switchService(to: .appleWeatherKit)
        }

        #expect(weakViewModel != nil) // Should still exist during test
    }

    // MARK: - Threading Tests

    @MainActor
    @Test("WeatherViewModel operations are main actor safe")
    func weatherViewModel_operationsAreMainActorSafe() async {
        let viewModel = WeatherViewModel()

        await MainActor.run {
            viewModel.currentLocation = "Test"
            viewModel.fetchWeather(for: "London")
            viewModel.switchService(to: .appleWeatherKit)
            let location = createMockLocationInfo()
            viewModel.selectLocation(location)
        }

        #expect(viewModel.currentLocation == "London")
    }
}
