//
//  File.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

@AppStoreGlobalActor
let navigationMiddleware: Middleware = { state, action in
    switch action {
    case .navigation(let navigationAction):
        switch navigationAction {
        case .setTab(let tab):
            // Handle any side effects when switching tabs, like analytics
            break
        case .presentSheet(let sheet):
            // Handle any side effects when presenting sheets, like analytics
            break
        default:
            break
        }
    default:
        break
    }
    return nil
}
