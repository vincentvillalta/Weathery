//
//  NavigationReducerTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
@testable import Weathery

struct NavigationReducerTests {

    // MARK: - Set Tab Tests

    @Test("Set tab updates selected tab")
    func setTab_updatesSelectedTab() {
        var state = NavigationState()
        let action = NavigationAction.setTab(.settings)
        
        navigationReducer(state: &state, action: action)

        #expect(state.selectedTab == .settings)
    }

    @Test("Set tab from settings to weather")
    func setTab_fromSettingsToWeather() {
        var state = NavigationState()
        state.selectedTab = .settings
        let action = NavigationAction.setTab(.weather)

        navigationReducer(state: &state, action: action)

        #expect(state.selectedTab == .weather)
    }

    // MARK: - Present Sheet Tests

    @Test("Present sheet sets sheet ID")
    func presentSheet_setsSheetId() {
        var state = NavigationState()
        let mockSheetId = SheetId.weatherSettings
        let action = NavigationAction.presentSheet(mockSheetId)

        navigationReducer(state: &state, action: action)

        #expect(state.sheetId == mockSheetId)
    }

    @Test("Present sheet replaces existing sheet")
    func presentSheet_replacesExistingSheet() {
        var state = NavigationState()
        state.sheetId = .weatherSettings
        let newSheetId = SheetId.serviceSelection
        let action = NavigationAction.presentSheet(newSheetId)

        navigationReducer(state: &state, action: action)

        #expect(state.sheetId == newSheetId)
    }

    // MARK: - Dismiss Sheet Tests

    @Test("Dismiss sheet clears sheet ID")
    func dismissSheet_clearsSheetId() {
        var state = NavigationState()
        state.sheetId = .locationSearch
        let action = NavigationAction.dismissSheet

        navigationReducer(state: &state, action: action)

        #expect(state.sheetId == nil)
    }

    @Test("Dismiss sheet when no sheet present")
    func dismissSheet_whenNoSheetPresent() {
        var state = NavigationState()
        state.sheetId = nil
        let action = NavigationAction.dismissSheet

        navigationReducer(state: &state, action: action)

        #expect(state.sheetId == nil)
    }

    // MARK: - Show Alert Tests

    @Test("Show alert sets message and flag")
    func showAlert_setsMessageAndFlag() {
        var state = NavigationState()
        let message = "Test alert message"
        let action = NavigationAction.showAlert(message)

        navigationReducer(state: &state, action: action)

        #expect(state.showingAlert == true)
        #expect(state.alertMessage == message)
    }

    @Test("Show alert replaces existing alert")
    func showAlert_replacesExistingAlert() {
        var state = NavigationState()
        state.showingAlert = true
        state.alertMessage = "Old message"

        let newMessage = "New alert message"
        let action = NavigationAction.showAlert(newMessage)

        navigationReducer(state: &state, action: action)

        #expect(state.showingAlert == true)
        #expect(state.alertMessage == newMessage)
    }

    // MARK: - Hide Alert Tests

    @Test("Hide alert clears flag and message")
    func hideAlert_clearsFlagAndMessage() {
        var state = NavigationState()
        state.showingAlert = true
        state.alertMessage = "Test message"
        let action = NavigationAction.hideAlert

        navigationReducer(state: &state, action: action)

        #expect(state.showingAlert == false)
        #expect(state.alertMessage == nil)
    }

    @Test("Hide alert when no alert showing")
    func hideAlert_whenNoAlertShowing() {
        var state = NavigationState()
        state.showingAlert = false
        state.alertMessage = nil
        let action = NavigationAction.hideAlert

        navigationReducer(state: &state, action: action)

        #expect(state.showingAlert == false)
        #expect(state.alertMessage == nil)
    }

    // MARK: - Set Loading Tests

    @Test("Set loading to true")
    func setLoading_toTrue() {
        var state = NavigationState()
        let action = NavigationAction.setLoading(true)

        navigationReducer(state: &state, action: action)

        #expect(state.isLoading == true)
    }

    @Test("Set loading to false")
    func setLoading_toFalse() {
        var state = NavigationState()
        state.isLoading = true
        let action = NavigationAction.setLoading(false)

        navigationReducer(state: &state, action: action)

        #expect(state.isLoading == false)
    }

    // MARK: - State Isolation Tests

    @Test("Actions don't affect unrelated state")
    func actions_dontAffectUnrelatedState() {
        var state = NavigationState()
        state.selectedTab = .weather
        state.sheetId = .searchHistory
        state.showingAlert = true
        state.alertMessage = "Original message"
        state.isLoading = true

        // Test that setting tab doesn't affect other properties
        let setTabAction = NavigationAction.setTab(.settings)
        navigationReducer(state: &state, action: setTabAction)

        #expect(state.selectedTab == .settings)
        #expect(state.sheetId == .searchHistory)
        #expect(state.showingAlert == true)
        #expect(state.alertMessage == "Original message")
        #expect(state.isLoading == true)
    }

    // MARK: - Initial State Tests

    @Test("Initial navigation state has correct defaults")
    func initialState_hasCorrectDefaults() {
        let state = NavigationState()

        #expect(state.selectedTab == .weather)
        #expect(state.tabPaths.isEmpty)
        #expect(state.path.isEmpty)
        #expect(state.sheetId == nil)
        #expect(state.showingAlert == false)
        #expect(state.alertMessage == nil)
        #expect(state.isLoading == false)
    }
}
