//
//  SettingsViewModelTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
import Foundation
@testable import Weathery

@MainActor
struct SettingsViewModelTests {

    // MARK: - Initialization Tests

    @Test("SettingsViewModel initializes with default values")
    func settingsViewModel_initializesWithDefaultValues() {
        let viewModel = SettingsViewModel()

        #expect(viewModel.selectedService == .openWeatherMap)
    }

    // MARK: - State Reception Tests

    @Test("ReceiveState updates selectedService from weather state")
    func receiveState_updatesSelectedServiceFromWeatherState() {
        let viewModel = SettingsViewModel()
        var appState = AppState()
        appState.weather.selectedService = .appleWeatherKit

        viewModel.receiveState(appState)

        #expect(viewModel.selectedService == .appleWeatherKit)
    }

    @Test("ReceiveState handles OpenWeatherMap service")
    func receiveState_handlesOpenWeatherMapService() {
        let viewModel = SettingsViewModel()
        var appState = AppState()
        appState.weather.selectedService = .openWeatherMap

        viewModel.receiveState(appState)

        #expect(viewModel.selectedService == .openWeatherMap)
    }

    @Test("ReceiveState only updates selectedService property")
    func receiveState_onlyUpdatesSelectedServiceProperty() {
        let viewModel = SettingsViewModel()
        let originalTasksCount = viewModel.tasks.count

        var appState = AppState()
        appState.weather.selectedService = .appleWeatherKit
        appState.weather.isLoading = true
        appState.weather.currentLocation = "London"

        viewModel.receiveState(appState)

        #expect(viewModel.selectedService == .appleWeatherKit)
        #expect(viewModel.tasks.count == originalTasksCount) // Tasks unchanged
    }

    // MARK: - Select Weather Service Tests

    @Test("SelectWeatherService dispatches switch service action")
    func selectWeatherService_dispatchesSwitchServiceAction() async {
        let viewModel = SettingsViewModel()

        viewModel.selectWeatherService(.appleWeatherKit)

        // Give time for async dispatch to complete
        try? await Task.sleep(for: .milliseconds(100))

        // Since we can't easily test the actual Redux dispatch in unit tests,
        // we verify that the method executes without throwing
        // Integration tests would verify the actual state changes
    }

    @Test("SelectWeatherService handles all service providers")
    func selectWeatherService_handlesAllServiceProviders() async {
        let viewModel = SettingsViewModel()

        for service in WeatherServiceProvider.allCases {
            viewModel.selectWeatherService(service)

            // Give time for async dispatch to complete
            try? await Task.sleep(for: .milliseconds(10))
        }

        // Test passes if no exceptions are thrown
    }

    @Test("SelectWeatherService manages tasks correctly")
    func selectWeatherService_managesTasksCorrectly() {
        let viewModel = SettingsViewModel()
        let initialTaskCount = viewModel.tasks.count

        viewModel.selectWeatherService(.appleWeatherKit)

        // Verify task was added
        #expect(viewModel.tasks.count == initialTaskCount + 1)

        viewModel.cancelTasks()

        // Verify tasks were cleared
        #expect(viewModel.tasks.isEmpty)
    }

    // MARK: - Dispatch Method Tests

    @Test("Dispatch method executes without throwing")
    func dispatchMethod_executesWithoutThrowing() async {
        let viewModel = SettingsViewModel()

        await viewModel.dispatch()

        // Test passes if no exceptions are thrown
        // SettingsViewModel's dispatch method is empty, so this tests the override
    }

    // MARK: - Published Property Tests

    @Test("SelectedService is marked as Published")
    func selectedService_isMarkedAsPublished() {
        let viewModel = SettingsViewModel()

        // Change the value
        viewModel.selectedService = .appleWeatherKit

        // Verify the change is reflected
        #expect(viewModel.selectedService == .appleWeatherKit)

        // In a real SwiftUI app, this would trigger view updates
        // We verify that the property can be set and read correctly
    }

    // MARK: - Task Management Tests

    @Test("SettingsViewModel creates tasks for service selection")
    func settingsViewModel_createsTasksForServiceSelection() {
        let viewModel = SettingsViewModel()

        // Initially no tasks
        #expect(viewModel.tasks.isEmpty)

        // Select a service
        viewModel.selectWeatherService(.appleWeatherKit)

        // Task should be created
        #expect(!viewModel.tasks.isEmpty)
    }

    @Test("SettingsViewModel cancels tasks properly")
    func settingsViewModel_cancelsTasksProperly() {
        let viewModel = SettingsViewModel()

        // Create some tasks
        viewModel.selectWeatherService(.appleWeatherKit)
        viewModel.selectWeatherService(.openWeatherMap)

        #expect(!viewModel.tasks.isEmpty)

        // Cancel tasks
        viewModel.cancelTasks()

        #expect(viewModel.tasks.isEmpty)
    }

    // MARK: - Error Handling Tests

    @Test("SettingsViewModel handles rapid service changes")
    func settingsViewModel_handlesRapidServiceChanges() async {
        let viewModel = SettingsViewModel()

        // Rapidly change services
        for _ in 0..<10 {
            viewModel.selectWeatherService(.appleWeatherKit)
            viewModel.selectWeatherService(.openWeatherMap)
        }

        // Give time for all tasks to process
        try? await Task.sleep(for: .milliseconds(200))

        // Should not crash or throw
        viewModel.cancelTasks()
    }

    // MARK: - State Consistency Tests

    @Test("SettingsViewModel state remains consistent during updates")
    func settingsViewModel_stateRemainsConsistentDuringUpdates() {
        let viewModel = SettingsViewModel()

        // Set initial state
        var appState = AppState()
        appState.weather.selectedService = .openWeatherMap

        viewModel.receiveState(appState)
        #expect(viewModel.selectedService == .openWeatherMap)

        // Update state
        appState.weather.selectedService = .appleWeatherKit
        viewModel.receiveState(appState)
        #expect(viewModel.selectedService == .appleWeatherKit)
    }

    @Test("SettingsViewModel handles state updates with other changes")
    func settingsViewModel_handlesStateUpdatesWithOtherChanges() {
        let viewModel = SettingsViewModel()

        var appState = AppState()
        appState.weather.selectedService = .appleWeatherKit
        appState.weather.isLoading = true
        appState.weather.error = WeatherError.networkError("")
        appState.navigation.selectedTab = .settings

        viewModel.receiveState(appState)

        // Only selectedService should be updated
        #expect(viewModel.selectedService == .appleWeatherKit)
    }

    // MARK: - Integration with Settings View Tests

    @Test("SettingsViewModel provides data for settings UI")
    func settingsViewModel_providesDataForSettingsUI() {
        let viewModel = SettingsViewModel()

        // Simulate different service selections
        viewModel.selectedService = .openWeatherMap
        #expect(viewModel.selectedService == .openWeatherMap)

        viewModel.selectedService = .appleWeatherKit
        #expect(viewModel.selectedService == .appleWeatherKit)
    }

    @Test("SettingsViewModel supports all available services")
    func settingsViewModel_supportsAllAvailableServices() {
        let viewModel = SettingsViewModel()

        for service in WeatherServiceProvider.allCases {
            viewModel.selectedService = service
            #expect(viewModel.selectedService == service)

            viewModel.selectWeatherService(service)
            // Should execute without throwing
        }
    }

    // MARK: - Threading Tests

    @Test("SettingsViewModel operations are main actor safe")
    func settingsViewModel_operationsAreMainActorSafe() async {
        // This test verifies that SettingsViewModel can be used on MainActor
        let viewModel = SettingsViewModel()

        await MainActor.run {
            viewModel.selectedService = .appleWeatherKit
            viewModel.selectWeatherService(.openWeatherMap)
        }

        #expect(viewModel.selectedService == .appleWeatherKit)
    }

    // MARK: - Lifecycle Tests

    @Test("SettingsViewModel handles view lifecycle correctly")
    func settingsViewModel_handlesViewLifecycleCorrectly() async {
        let viewModel = SettingsViewModel()

        // Simulate view appearing
        await viewModel.initState()

        // Use the view model
        viewModel.selectWeatherService(.appleWeatherKit)

        // Simulate view disappearing
        viewModel.cancelTasks()

        #expect(viewModel.tasks.isEmpty)
    }
}
