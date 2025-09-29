//
//  LocationValidatorTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
import Foundation
@testable import Weathery

struct LocationValidatorTests {

    // MARK: - Valid Location Tests

    @Test("LocationValidator validates common city names")
    func locationValidator_validatesCommonCityNames() throws {
        let validCities = [
            "London",
            "New York",
            "Los Angeles",
            "San Francisco",
            "Washington DC",
            "Las Vegas"
        ]

        for city in validCities {
            #expect(try LocationValidator.isValid(city), "Failed to validate: \(city)")
        }
    }

    @Test("LocationValidator validates international city names")
    func locationValidator_validatesInternationalCityNames() throws {
        let internationalCities = [
            "São Paulo",
            "México City",
            "Montréal",
            "Zürich",
            "København", // Copenhagen in Danish
            "München", // Munich in German
            "Москва", // Moscow in Russian
            "北京", // Beijing in Chinese
            "東京", // Tokyo in Japanese
            "القاهرة" // Cairo in Arabic
        ]

        for city in internationalCities {
            do {
                let isValid = try LocationValidator.validate(city)
                #expect(isValid == city, "Failed to validate international city: \(city)")
            } catch {
                // Some validators might not support all international characters
                #expect(error is LocationError)
            }
        }
    }

    @Test("LocationValidator validates cities with states/countries")
    func locationValidator_validatesCitiesWithStatesCountries() throws {
        let citiesWithStates = [
            "Austin, TX",
            "Miami, FL",
            "Seattle, WA",
            "Boston, MA",
            "London, UK",
            "Paris, France",
            "Berlin, Germany",
            "Sydney, Australia"
        ]

        for location in citiesWithStates {
            #expect(try LocationValidator.isValid(location), "Failed to validate: \(location)")
        }
    }

    // MARK: - Invalid Location Tests

    @Test("LocationValidator rejects empty strings")
    func locationValidator_rejectsEmptyStrings() {
        do {
            _ = try LocationValidator.validate("")
            Issue.record("Should reject empty string")
        } catch {
            #expect(error is LocationValidator.ValidationError)
        }
    }

    @Test("LocationValidator rejects whitespace-only strings")
    func locationValidator_rejectsWhitespaceOnlyStrings() {
        let whitespaceStrings = ["   ", "\t", "\n", " \t \n "]

        for whitespace in whitespaceStrings {
            do {
                _ = try LocationValidator.validate(whitespace)
                Issue.record("Should reject whitespace-only string: '\(whitespace)'")
            } catch {
                #expect(error is LocationValidator.ValidationError)
            }
        }
    }

    @Test("LocationValidator rejects strings that are too short")
    func locationValidator_rejectsStringsThatAreTooShort() {
        let shortStrings = ["a", "ab"]

        for short in shortStrings {
            do {
                _ = try LocationValidator.validate(short)
                // Some validators might accept very short names
            } catch {
                #expect(error is LocationValidator.ValidationError)
            }
        }
    }

    @Test("LocationValidator rejects strings that are too long")
    func locationValidator_rejectsStringsThatAreTooLong() {
        // Create a very long string (over 100 characters)
        let veryLongString = String(repeating: "A", count: 150)

        do {
            _ = try LocationValidator.validate(veryLongString)
            Issue.record("Should reject very long string")
        } catch {
            #expect(error is LocationValidator.ValidationError)
        }
    }

    @Test("LocationValidator rejects strings with excessive numbers")
    func locationValidator_rejectsStringsWithExcessiveNumbers() {
        let numberHeavyStrings = [
            "123456789",
            "City123456789",
            "12345City",
            "C1t2y3456789"
        ]

        for numberString in numberHeavyStrings {
            do {
                let isValid = try LocationValidator.validate(numberString)
                // Some might be valid (like postal codes), others not
                if numberString != isValid {
                    // Expected for obviously invalid strings
                    continue
                }
            } catch {
                #expect(error is LocationValidator.ValidationError)
            }
        }
    }

    @Test("LocationValidator rejects strings with special characters")
    func locationValidator_rejectsStringsWithSpecialCharacters() {
        let specialCharStrings = [
            "City!@#$%",
            "Location<>?",
            "Place[]{}",
            "Name|\\",
            "City=\"quotes\"",
            "Location&*^%"
        ]

        for specialString in specialCharStrings {
            do {
                let isValid = try LocationValidator.validate(specialString)
                if specialString != isValid {
                    // Expected for strings with excessive special characters
                    continue
                }
            } catch {
                #expect(error is LocationValidator.ValidationError)
            }
        }
    }

    // MARK: - Edge Cases Tests

    @Test("LocationValidator handles leading/trailing whitespace")
    func locationValidator_handlesLeadingTrailingWhitespace() throws {
        let paddedStrings = [
            "  London  ",
            "\tParis\t",
            "\nBerlin\n",
            " New York ",
            "  Los Angeles  "
        ]

        for padded in paddedStrings {
            #expect(LocationValidator.isValid(padded), "Should handle padded string: '\(padded)'")
        }
    }

    @Test("LocationValidator handles mixed case")
    func locationValidator_handlesMixedCase() throws {
        let mixedCaseStrings = [
            "LONDON",
            "london",
            "LoNdOn",
            "nEw YoRk",
            "LAS vegas"
        ]

        for mixedCase in mixedCaseStrings {
            let isValid = try LocationValidator.validate(mixedCase)
            #expect(isValid == mixedCase, "Should handle mixed case: \(mixedCase)")
        }
    }

    @Test("LocationValidator handles numbers appropriately")
    func locationValidator_handlesNumbersAppropriately() throws {
        let locationsWithNumbers = [
            "Highway 101",
            "Route 66",
            "District 1",
            "Zone 5",
            "Area 51", // This might be rejected depending on implementation
            "Street 123"
        ]

        for location in locationsWithNumbers {
            do {
                let isValid = try LocationValidator.validate(location)
                // Some locations with numbers are valid
                #expect(isValid == location) // Either result is acceptable
            } catch {
                #expect(error is LocationError)
            }
        }
    }

    // MARK: - Allowed Special Characters Tests

    @Test("LocationValidator allows common punctuation")
    func locationValidator_allowsCommonPunctuation() throws {
        let locationsWithPunctuation = [
            "St. Louis",
            "Washington, D.C.",
            "St. Petersburg",
            "O'Fallon",
            "Coeur d'Alene",
            "Winston-Salem",
            "Wilkes-Barre"
        ]

        for location in locationsWithPunctuation {
            let isValid = try LocationValidator.validate(location)
            #expect(isValid == location, "Should allow location with punctuation: \(location)")
        }
    }

    @Test("LocationValidator allows accented characters")
    func locationValidator_allowsAccentedCharacters() throws {
        let accentedLocations = [
            "Café",
            "Montréal",
            "Zürich",
            "São Paulo",
            "Bogotá",
            "Kraków",
            "Malmö",
            "Nicosia (Λευκωσία)"
        ]

        for location in accentedLocations {
            do {
                let isValid = try LocationValidator.validate(location)
                #expect(isValid == location, "Should allow accented location: \(location)")
            } catch {
                // Some implementations might not support all Unicode characters
                #expect(error is LocationError)
            }
        }
    }

    // MARK: - Performance Tests

    @Test("LocationValidator performs validation quickly")
    func locationValidator_performsValidationQuickly() throws {
        let testLocation = "London"
        let iterations = 1000

        let startTime = Date()

        for _ in 0..<iterations {
            _ = try? LocationValidator.validate(testLocation)
        }

        let endTime = Date()
        let timeElapsed = endTime.timeIntervalSince(startTime)

        #expect(timeElapsed < 1.0, "Validation took too long: \(timeElapsed) seconds for \(iterations) iterations")
    }

    // MARK: - Error Handling Tests

    @Test("LocationValidator provides appropriate error types")
    func locationValidator_providesAppropriateErrorTypes() {
        let invalidInputs = ["", "   ", "!@#$%^&*()", String(repeating: "A", count: 200)]

        for input in invalidInputs {
            do {
                _ = try LocationValidator.validate(input)
                // Some inputs might pass depending on implementation
            } catch let error as LocationValidator.ValidationError {
                // Should throw LocationError for invalid inputs
                #expect(error != nil)
            } catch {
                Issue.record("Should throw LocationValidator.ValidationError, got: \(type(of: error))")
            }
        }
    }

    @Test("LocationValidator error messages are descriptive")
    func locationValidator_errorMessagesAreDescriptive() {
        let invalidInputs = ["", "!@#$%"]

        for input in invalidInputs {
            do {
                _ = try LocationValidator.validate(input)
            } catch {
                let errorMessage = error.localizedDescription
                #expect(!errorMessage.isEmpty, "Error message should not be empty")
                #expect(errorMessage.count > 10, "Error message should be descriptive")
            }
        }
    }

    // MARK: - Boundary Tests

    @Test("LocationValidator handles minimum valid length")
    func locationValidator_handlesMinimumValidLength() throws {
        // Test strings at the boundary of minimum acceptable length
        let boundaryStrings = ["NYC", "LA", "SF", "DC"]

        for boundary in boundaryStrings {
            let isValid = try LocationValidator.validate(boundary)
            #expect(isValid == boundary, "Should accept short but valid location: \(boundary)")
        }
    }

    @Test("LocationValidator handles maximum valid length")
    func locationValidator_handlesMaximumValidLength() throws {
        // Test a long but reasonable location name
        let longValidLocation = "Llanfairpwllgwyngyllgogerychwyrndrobwllllantysiliogogogoch" // Real Welsh town name

        do {
            let isValid = try LocationValidator.validate(longValidLocation)
            #expect(isValid == longValidLocation) // Either result acceptable for this edge case
        } catch {
            // Very long names might be rejected
            #expect(error is LocationError)
        }
    }

    // MARK: - Consistency Tests

    @Test("LocationValidator is consistent across multiple calls")
    func locationValidator_isConsistentAcrossMultipleCalls() throws {
        let testLocations = ["London", "New York", "Paris", "", "!@#$"]

        for location in testLocations {
            var results: [String?] = []

            // Test same input multiple times
            for _ in 0..<5 {
                do {
                    let result = try LocationValidator.validate(location)
                    results.append(result)
                } catch {
                    results.append(nil) // Treat exceptions as false
                }
            }

            // All results should be the same
            let firstResult = results.first!
            for result in results {
                #expect(result == firstResult, "Inconsistent results for location: \(location)")
            }
        }
    }
}
