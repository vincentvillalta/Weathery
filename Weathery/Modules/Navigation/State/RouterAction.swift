//
//  RouterAction.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

enum RouterAction: Hashable {
    case tab(AppTab)
    case back(String?)
    case deepLink(URL)
    case screenView(String)
    case weatherDetail(LocationInfo)
    case forecast(LocationInfo)
    case locationSearch
    case weatherSettings
    case serviceSelection
    case searchHistory
}
