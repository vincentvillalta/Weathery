//
//  AppTab.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

enum AppTab: String, CaseIterable {
    case weather = "Weather"
    case settings = "Settings"

    var displayName: String {
        return rawValue
    }

    var icon: String {
        switch self {
        case .weather:
            return "cloud.sun.fill"
        case .settings:
            return "gear"
        }
    }
}
