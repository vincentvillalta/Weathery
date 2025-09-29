//
//  NetworkError.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

enum NetworkError: Error, Equatable {
    case invalidURL
    case invalidResponse
    case httpError(Int)
    case encodingError(String)
    case decodingError(String)
    case unknownError
    
    var localizedDescription: String {
        switch self {
            case .invalidURL:
                return "Invalid URL"
            case .invalidResponse:
                return "Invalid response received"
            case .httpError(let code):
                return "HTTP error with code: \(code)"
            case .encodingError(let message):
                return "Encoding error: \(message)"
            case .decodingError(let message):
                return "Decoding error: \(message)"
            case .unknownError:
                return "Unknown network error"
        }
    }
}
