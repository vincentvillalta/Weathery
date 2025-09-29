//
//  Middleware.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

typealias Middleware = (AppState, AppAction) async -> AsyncStream<AppAction>?
