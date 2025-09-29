//
//  File.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

func appInfoReducer(state: inout GlobalState, action: GlobalAction) {
    switch action {
    case .setLoading(let isLoading):
        state.isLoading = isLoading
    case .setError(let error):
        state.error = error
    case .clearError:
        state.error = nil
    }
}
