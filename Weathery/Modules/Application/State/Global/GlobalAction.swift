//
//  AppInfoAction.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum GlobalAction {
    case setLoading(Bool)
    case setError(AppError?)
    case clearError
}
