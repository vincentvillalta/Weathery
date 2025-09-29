//
//  LocationError.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

enum LocationError: Error, Equatable {
    case invalidLocation(String)
    
    var localizedDescription: String {
        switch self {
            case .invalidLocation(let location):
                return "Invalid location: \(location)"
        }
    }
}
