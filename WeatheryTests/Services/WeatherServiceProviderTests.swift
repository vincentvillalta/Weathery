//
//  WeatherServiceProviderTests.swift
//  WeatheryTests
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
@testable import Weathery

@Suite("WeatherServiceProvider Tests")
struct WeatherServiceProviderTests {
    @Test("allCases contains both providers")
    func allCases_containsBoth() {
        #expect(WeatherServiceProvider.allCases.contains(.openWeatherMap))
        #expect(WeatherServiceProvider.allCases.contains(.appleWeatherKit))
        #expect(WeatherServiceProvider.allCases.count == 2)
    }

    @Test("displayName returns expected values")
    func displayName_returnsExpected() {
        #expect(WeatherServiceProvider.openWeatherMap.displayName == "OpenWeatherMap")
        #expect(WeatherServiceProvider.appleWeatherKit.displayName == "Apple WeatherKit")
    }

    @Test("rawValue matches coding values")
    func rawValue_matches() {
        #expect(WeatherServiceProvider.openWeatherMap.rawValue == "OpenWeatherMap")
        #expect(WeatherServiceProvider.appleWeatherKit.rawValue == "AppleWeatherKit")
    }
}
