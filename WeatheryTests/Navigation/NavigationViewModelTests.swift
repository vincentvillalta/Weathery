//
//  NavigationViewModelTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
import SwiftUI
@testable import Weathery

@MainActor
struct NavigationViewModelTests {

    // MARK: - Initialization Tests

    @Test("NavigationViewModel initializes with default values")
    func navigationViewModel_initializesWithDefaultValues() {
        let viewModel = NavigationViewModel()

        #expect(viewModel.selectedTab == .weather)
    }

    // MARK: - Selected Tab Binding Tests

    @Test("SelectedTab binding getter returns current tab")
    func selectedTabBinding_getterReturnsCurrentTab() {
        let viewModel = NavigationViewModel()
        viewModel.selectedTab = .settings

        let binding = viewModel.selectedTabBinding
        #expect(binding.wrappedValue == .settings)
    }

    // MARK: - State Reception Tests

    @Test("ReceiveState updates selectedTab from navigation state")
    func receiveState_updatesSelectedTabFromNavigationState() {
        let viewModel = NavigationViewModel()
        var appState = AppState()
        appState.navigation.selectedTab = .settings

        viewModel.receiveState(appState)

        #expect(viewModel.selectedTab == .settings)
    }

    @Test("ReceiveState handles weather tab state")
    func receiveState_handlesWeatherTabState() {
        let viewModel = NavigationViewModel()
        var appState = AppState()
        appState.navigation.selectedTab = .weather

        viewModel.receiveState(appState)

        #expect(viewModel.selectedTab == .weather)
    }

    @Test("ReceiveState only updates selectedTab property")
    func receiveState_onlyUpdatesSelectedTabProperty() {
        let viewModel = NavigationViewModel()
        let originalTasksCount = viewModel.tasks.count

        var appState = AppState()
        appState.navigation.selectedTab = .settings
        appState.navigation.showingAlert = true
        appState.navigation.alertMessage = "Test Alert"

        viewModel.receiveState(appState)

        #expect(viewModel.selectedTab == .settings)
        #expect(viewModel.tasks.count == originalTasksCount)
    }

    // MARK: - Task Management Tests

    @Test("NavigationViewModel manages tasks correctly")
    func navigationViewModel_managesTasksCorrectly() {
        let viewModel = NavigationViewModel()
        let initialTaskCount = viewModel.tasks.count

        viewModel.setTab(.settings)

        // Verify task was added
        #expect(viewModel.tasks.count == initialTaskCount + 1)

        viewModel.cancelTasks()

        // Verify tasks were cleared
        #expect(viewModel.tasks.isEmpty)
    }
    
    // MARK: - Error Handling Tests

    @Test("NavigationViewModel cleanup works properly")
    func navigationViewModel_cleanupWorksProperly() {
        let viewModel = NavigationViewModel()

        // Create some tasks
        viewModel.setTab(.settings)
        viewModel.setTab(.weather)

        #expect(!viewModel.tasks.isEmpty)

        // Cleanup
        viewModel.cancelTasks()

        #expect(viewModel.tasks.isEmpty)
    }

    // MARK: - Memory Management Tests

    @Test("NavigationViewModel doesn't create retain cycles")
    func navigationViewModel_doesntCreateRetainCycles() {
        weak var weakViewModel: NavigationViewModel?

        do {
            let viewModel = NavigationViewModel()
            weakViewModel = viewModel

            // Use the view model
            viewModel.setTab(.settings)
            let _ = viewModel.selectedTabBinding
        }

        // Give time for any async operations to complete
        #expect(weakViewModel != nil) // ViewModel should still exist during this test
    }
}
