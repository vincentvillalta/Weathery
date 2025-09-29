//
//  AppState.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

struct AppState {
    var app = GlobalState()
    var navigation = NavigationState()
    var weather = WeatherState()
}
