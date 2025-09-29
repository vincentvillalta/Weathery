//
//  NavigationAction.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum NavigationAction {
    case setTab(AppTab)
    case presentSheet(SheetId)
    case dismissSheet
    case showAlert(String)
    case hideAlert
    case setLoading(Bool)
}
