//
//  AppAction.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum AppAction {
    case appBecameActive
    case weather(WeatherAction)
    case navigation(NavigationAction)
    case app(GlobalAction)
}
