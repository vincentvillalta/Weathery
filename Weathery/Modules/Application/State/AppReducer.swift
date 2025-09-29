//
//  File.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

func appReducer(state: inout AppState, action: AppAction) {
    switch action {
    case .weather(let action):
        weatherReducer(state: &state.weather, action: action)
    case .navigation(let action):
        navigationReducer(state: &state.navigation, action: action)
    case .app(let action):
        appInfoReducer(state: &state.app, action: action)
    case .appBecameActive:
        break
    }
}
