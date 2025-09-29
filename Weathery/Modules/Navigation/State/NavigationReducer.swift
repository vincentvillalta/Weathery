//
//  NavigationReducer.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

func navigationReducer(state: inout NavigationState, action: NavigationAction) {
    switch action {
    case .setTab(let tab):
        state.selectedTab = tab

    case .presentSheet(let sheet):
        state.sheetId = sheet

    case .dismissSheet:
        state.sheetId = nil

    case .showAlert(let message):
        state.alertMessage = message
        state.showingAlert = true

    case .hideAlert:
        state.showingAlert = false
        state.alertMessage = nil

    case .setLoading(let isLoading):
        state.isLoading = isLoading
    }
}
