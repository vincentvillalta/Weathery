//
//  WeatherReducerTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
import Foundation
@testable import Weathery

struct WeatherReducerTests {

    // MARK: - Test Data Factories

    private func createMockLocation() -> LocationInfo {
        LocationInfo(
            name: "New York",
            country: "United States",
            region: "New York",
            latitude: 40.7128,
            longitude: -74.0060,
            timezone: "America/New_York"
        )
    }

    private func createMockCurrentWeather() -> CurrentWeather {
        CurrentWeather(
            temperature: 22.5,
            feelsLike: 24.0,
            humidity: 65,
            pressure: 1013.2,
            windSpeed: 10.5,
            windDirection: 180,
            visibility: 10.0,
            uvIndex: 5.0,
            condition: .clear,
            isDay: true
        )
    }

    private func createMockWeatherData() -> WeatherData {
        WeatherData(
            location: createMockLocation(),
            current: createMockCurrentWeather(),
            forecast: nil,
            source: .openWeatherMap
        )
    }

    // MARK: - Set Location Tests

    @Test("Set location updates current location and clears error")
    func setLocation_updatesCurrentLocationAndClearsError() {
        var state = WeatherState()
        state.error = WeatherError.serviceUnavailable(.appleWeatherKit)
        let location = "Paris"
        let action = WeatherAction.setLocation(location)

        weatherReducer(state: &state, action: action)

        #expect(state.currentLocation == location)
        #expect(state.error == nil)
    }

    @Test("Set location with empty string")
    func setLocation_withEmptyString() {
        var state = WeatherState()
        state.currentLocation = "Old Location"
        let action = WeatherAction.setLocation("")

        weatherReducer(state: &state, action: action)

        #expect(state.currentLocation == "")
        #expect(state.error == nil)
    }

    // MARK: - Fetch Weather Tests

    @Test("Fetch weather sets loading and clears error")
    func fetchWeather_setsLoadingAndClearsError() {
        var state = WeatherState()
        state.error = WeatherError.invalidLocation("test")
        let action = WeatherAction.fetchWeather("London")

        weatherReducer(state: &state, action: action)

        #expect(state.isLoading == true)
        #expect(state.error == nil)
    }

    @Test("Fetch weather preserves existing state except loading and error")
    func fetchWeather_preservesExistingState() {
        var state = WeatherState()
        state.currentLocation = "Current Location"
        state.selectedService = .appleWeatherKit
        state.searchHistory = ["Previous", "Searches"]
        let action = WeatherAction.fetchWeather("New Location")

        weatherReducer(state: &state, action: action)

        #expect(state.currentLocation == "Current Location")
        #expect(state.selectedService == .appleWeatherKit)
        #expect(state.searchHistory == ["Previous", "Searches"])
        #expect(state.isLoading == true)
        #expect(state.error == nil)
    }

    // MARK: - Weather Loaded Tests

    @Test("Weather loaded updates state correctly")
    func weatherLoaded_updatesStateCorrectly() {
        var state = WeatherState()
        state.isLoading = true
        state.error = WeatherError.networkError("")
        let weatherData = createMockWeatherData()
        let action = WeatherAction.weatherLoaded(weatherData)

        weatherReducer(state: &state, action: action)

        #expect(state.weatherData == weatherData)
        #expect(state.isLoading == false)
        #expect(state.error == nil)
        #expect(state.lastSearchedLocation == weatherData.location.name)
    }

    @Test("Weather loaded sets last searched location")
    func weatherLoaded_setsLastSearchedLocation() {
        var state = WeatherState()
        let weatherData = createMockWeatherData()
        let action = WeatherAction.weatherLoaded(weatherData)

        weatherReducer(state: &state, action: action)

        #expect(state.lastSearchedLocation == "New York")
    }

    // MARK: - Weather Error Tests

    @Test("Weather error sets error and stops loading")
    func weatherError_setsErrorAndStopsLoading() {
        var state = WeatherState()
        state.isLoading = true
        let error = WeatherError.invalidLocation("Invalid City")
        let action = WeatherAction.weatherError(error)

        weatherReducer(state: &state, action: action)

        #expect(state.error == error)
        #expect(state.isLoading == false)
    }

    @Test("Weather error preserves existing weather data")
    func weatherError_preservesExistingWeatherData() {
        var state = WeatherState()
        let existingWeatherData = createMockWeatherData()
        state.weatherData = existingWeatherData
        let error = WeatherError.networkError("")
        let action = WeatherAction.weatherError(error)

        weatherReducer(state: &state, action: action)

        #expect(state.weatherData == existingWeatherData)
        #expect(state.error == error)
    }

    // MARK: - Switch Service Tests

    @Test("Switch service updates service and clears data")
    func switchService_updatesServiceAndClearsData() {
        var state = WeatherState()
        state.selectedService = .openWeatherMap
        state.weatherData = createMockWeatherData()
        state.error = WeatherError.networkError("")
        let newService = WeatherServiceProvider.appleWeatherKit
        let action = WeatherAction.switchService(newService)

        weatherReducer(state: &state, action: action)

        #expect(state.selectedService == newService)
        #expect(state.weatherData == nil)
        #expect(state.error == nil)
    }

    @Test("Switch service preserves location and history")
    func switchService_preservesLocationAndHistory() {
        var state = WeatherState()
        state.currentLocation = "London"
        state.searchHistory = ["Paris", "Berlin"]
        let newService = WeatherServiceProvider.appleWeatherKit
        let action = WeatherAction.switchService(newService)

        weatherReducer(state: &state, action: action)

        #expect(state.currentLocation == "London")
        #expect(state.searchHistory == ["Paris", "Berlin"])
        #expect(state.selectedService == newService)
    }

    // MARK: - Set Loading Tests

    @Test("Set loading to true")
    func setLoading_toTrue() {
        var state = WeatherState()
        let action = WeatherAction.setLoading(true)

        weatherReducer(state: &state, action: action)

        #expect(state.isLoading == true)
    }

    @Test("Set loading to false")
    func setLoading_toFalse() {
        var state = WeatherState()
        state.isLoading = true
        let action = WeatherAction.setLoading(false)

        weatherReducer(state: &state, action: action)

        #expect(state.isLoading == false)
    }

    // MARK: - Clear Error Tests

    @Test("Clear error removes error")
    func clearError_removesError() {
        var state = WeatherState()
        state.error = WeatherError.networkError("")
        let action = WeatherAction.clearError

        weatherReducer(state: &state, action: action)

        #expect(state.error == nil)
    }

    @Test("Clear error when no error present")
    func clearError_whenNoErrorPresent() {
        var state = WeatherState()
        state.error = nil
        let action = WeatherAction.clearError

        weatherReducer(state: &state, action: action)

        #expect(state.error == nil)
    }

    // MARK: - Search History Tests

    @Test("Add to search history adds new location at beginning")
    func addToSearchHistory_addsNewLocationAtBeginning() {
        var state = WeatherState()
        state.searchHistory = ["Paris", "London"]
        let newLocation = "New York"
        let action = WeatherAction.addToSearchHistory(newLocation)

        weatherReducer(state: &state, action: action)

        #expect(state.searchHistory == ["New York", "Paris", "London"])
    }

    @Test("Add to search history doesn't add duplicate")
    func addToSearchHistory_doesntAddDuplicate() {
        var state = WeatherState()
        state.searchHistory = ["Paris", "London", "Berlin"]
        let existingLocation = "Paris"
        let action = WeatherAction.addToSearchHistory(existingLocation)

        weatherReducer(state: &state, action: action)

        #expect(state.searchHistory == ["Paris", "London", "Berlin"])
    }

    @Test("Add to search history limits to 10 items")
    func addToSearchHistory_limitsTo10Items() {
        var state = WeatherState()
        state.searchHistory = Array(1...10).map { "City \($0)" }
        let newLocation = "New City"
        let action = WeatherAction.addToSearchHistory(newLocation)

        weatherReducer(state: &state, action: action)

        #expect(state.searchHistory.count == 10)
        #expect(state.searchHistory.first == "New City")
        #expect(!state.searchHistory.contains("City 10"))
    }

    @Test("Clear search history empties array")
    func clearSearchHistory_emptiesArray() {
        var state = WeatherState()
        state.searchHistory = ["Paris", "London", "Berlin"]
        let action = WeatherAction.clearSearchHistory

        weatherReducer(state: &state, action: action)

        #expect(state.searchHistory.isEmpty)
    }

    // MARK: - Location Search Tests

    @Test("Search locations sets searching flag and clears error")
    func searchLocations_setsSearchingFlagAndClearsError() {
        var state = WeatherState()
        state.error = WeatherError.networkError("")
        let action = WeatherAction.searchLocations("London")

        weatherReducer(state: &state, action: action)

        #expect(state.isSearching == true)
        #expect(state.error == nil)
    }

    @Test("Locations loaded updates results and stops searching")
    func locationsLoaded_updatesResultsAndStopsSearching() {
        var state = WeatherState()
        state.isSearching = true
        let locations = [createMockLocation()]
        let action = WeatherAction.locationsLoaded(locations)

        weatherReducer(state: &state, action: action)

        #expect(state.searchResults == locations)
        #expect(state.isSearching == false)
    }

    @Test("Location search error sets error and clears results")
    func locationSearchError_setsErrorAndClearsResults() {
        var state = WeatherState()
        state.isSearching = true
        state.searchResults = [createMockLocation()]
        let error = WeatherError.networkError("")
        let action = WeatherAction.locationSearchError(error)

        weatherReducer(state: &state, action: action)

        #expect(state.error == error)
        #expect(state.isSearching == false)
        #expect(state.searchResults.isEmpty)
    }

    // MARK: - State Isolation Tests

    @Test("Actions don't affect unrelated state")
    func actions_dontAffectUnrelatedState() {
        var state = WeatherState()
        state.currentLocation = "Original Location"
        state.selectedService = .openWeatherMap
        state.searchHistory = ["History1", "History2"]
        state.lastSearchedLocation = "Last Location"

        // Test that setting loading doesn't affect other properties
        let setLoadingAction = WeatherAction.setLoading(true)
        weatherReducer(state: &state, action: setLoadingAction)

        #expect(state.currentLocation == "Original Location")
        #expect(state.selectedService == .openWeatherMap)
        #expect(state.searchHistory == ["History1", "History2"])
        #expect(state.lastSearchedLocation == "Last Location")
        #expect(state.isLoading == true)
    }

    // MARK: - Initial State Tests

    @Test("Initial weather state has correct defaults")
    func initialWeatherState_hasCorrectDefaults() {
        let state = WeatherState()

        #expect(state.currentLocation.isEmpty)
        #expect(state.weatherData == nil)
        #expect(state.selectedService == .openWeatherMap)
        #expect(state.isLoading == false)
        #expect(state.error == nil)
        #expect(state.searchHistory.isEmpty)
        #expect(state.lastSearchedLocation == nil)
        #expect(state.searchResults.isEmpty)
        #expect(state.isSearching == false)
    }

    // MARK: - Complex Workflow Tests

    @Test("Complete weather fetch workflow")
    func completeWeatherFetchWorkflow() {
        var state = WeatherState()

        // 1. Set location
        weatherReducer(state: &state, action: .setLocation("London"))
        #expect(state.currentLocation == "London")

        // 2. Start fetch
        weatherReducer(state: &state, action: .fetchWeather("London"))
        #expect(state.isLoading == true)

        // 3. Add to history
        weatherReducer(state: &state, action: .addToSearchHistory("London"))
        #expect(state.searchHistory == ["London"])

        // 4. Complete with data
        let weatherData = createMockWeatherData()
        weatherReducer(state: &state, action: .weatherLoaded(weatherData))
        #expect(state.weatherData == weatherData)
        #expect(state.isLoading == false)
        #expect(state.error == nil)
    }

    @Test("Weather fetch error workflow")
    func weatherFetchErrorWorkflow() {
        var state = WeatherState()

        // 1. Start fetch
        weatherReducer(state: &state, action: .fetchWeather("InvalidCity"))
        #expect(state.isLoading == true)

        // 2. Error occurs
        let error = WeatherError.invalidLocation("InvalidCity")
        weatherReducer(state: &state, action: .weatherError(error))
        #expect(state.error == error)
        #expect(state.isLoading == false)

        // 3. Clear error
        weatherReducer(state: &state, action: .clearError)
        #expect(state.error == nil)
    }
}
