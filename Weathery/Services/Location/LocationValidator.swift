//
//  LocationValidator.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//


import Foundation

struct LocationValidator {
    enum ValidationError: Error, Equatable {
        case empty
        case tooShort
        case tooLong
        case invalidCharacters
        case onlyNumbers
        case onlySpecialCharacters

        var localizedDescription: String {
            switch self {
            case .empty:
                return "Location cannot be empty"
            case .tooShort:
                return "Location must be at least 2 characters long"
            case .tooLong:
                return "Location cannot exceed 100 characters"
            case .invalidCharacters:
                return "Location contains invalid characters"
            case .onlyNumbers:
                return "Location cannot contain only numbers"
            case .onlySpecialCharacters:
                return "Location cannot contain only special characters"
            }
        }
    }

    static func validate(_ location: String) throws -> String {
        let trimmedLocation = location.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedLocation.isEmpty else {
            throw ValidationError.empty
        }

        guard trimmedLocation.count >= 2 else {
            throw ValidationError.tooShort
        }

        guard trimmedLocation.count <= 100 else {
            throw ValidationError.tooLong
        }

        let allowedCharacterSet = CharacterSet.letters
            .union(.decimalDigits)
            .union(.whitespaces)
            .union(CharacterSet(charactersIn: "'-.,()"))

        guard trimmedLocation.unicodeScalars.allSatisfy({ allowedCharacterSet.contains($0) }) else {
            throw ValidationError.invalidCharacters
        }

        let numbersOnlyRegex = "^[0-9\\s]+$"
        if trimmedLocation.range(of: numbersOnlyRegex, options: .regularExpression) != nil {
            throw ValidationError.onlyNumbers
        }

        let specialCharsOnlyRegex = "^[\\s\\-',\\.\\(\\)]+$"
        if trimmedLocation.range(of: specialCharsOnlyRegex, options: .regularExpression) != nil {
            throw ValidationError.onlySpecialCharacters
        }

        return trimmedLocation
    }

    static func isValid(_ location: String) -> Bool {
        do {
            _ = try validate(location)
            return true
        } catch {
            return false
        }
    }
}
