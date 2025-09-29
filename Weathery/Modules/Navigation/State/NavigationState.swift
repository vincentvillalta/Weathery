//
//  NavigationState.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

struct NavigationState {
    var selectedTab: AppTab = .weather
    var tabPaths: [AppTab: [RouterAction]] = [:]
    var path: [RouterAction] = []
    var sheetId: SheetId?
    var showingAlert = false
    var alertMessage: String?
    var isLoading = false
}
