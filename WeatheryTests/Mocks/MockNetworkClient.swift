//
//  MockNetworkClient.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Testing
@testable import Weathery

class MockNetworkClient: NetworkClientProtocol {
    var executeResult: Result<Any, Error>?
    var capturedRequest: NetworkRequest?
    
    func reset() {
        executeResult = nil
        capturedRequest = nil
    }
    
    func execute<RequestBody, T>(
        _ request: Weathery.NetworkRequest,
        body: RequestBody,
        responseType: T.Type
    ) async throws -> T where RequestBody: Encodable, T: Decodable {
        capturedRequest = request
        switch executeResult {
            case .success(let data):
                guard let typedData = data as? T else {
                    throw NetworkError.invalidResponse
                }
                return typedData
            case .failure(let error):
                throw error
            case .none:
                throw NetworkError.invalidResponse
        }
    }
    
    func execute<T>(
        _ request: Weathery.NetworkRequest,
        responseType: T.Type
    ) async throws -> T where T: Decodable {
        capturedRequest = request
        switch executeResult {
            case .success(let data):
                guard let typedData = data as? T else {
                    throw NetworkError.invalidResponse
                }
                return typedData
            case .failure(let error):
                throw error
            case .none:
                throw NetworkError.invalidResponse
        }
    }
}

extension MockNetworkClient {
    // MARK: - Test Data Factories
    func createMockLocationInfoArray() -> [LocationInfo] {
        [
            LocationInfo(
                name: "London",
                country: "United Kingdom",
                region: "England",
                latitude: 51.5074,
                longitude: -0.1278,
                timezone: "Europe/London"
            ),
            LocationInfo(
                name: "London",
                country: "Canada",
                region: "Ontario",
                latitude: 42.9849,
                longitude: -81.2453,
                timezone: "America/Toronto"
            )
        ]
    }
    
    func createMockOpenWeatherMapLocationResponse() -> [OpenWeatherMapLocationResponse] {
        [
            OpenWeatherMapLocationResponse(
                name: "London",
                country: "GB",
                state: "England",
                lat: 51.5074,
                lon: -0.1278
            ),
            OpenWeatherMapLocationResponse(
                name: "London",
                country: "CA",
                state: "Ontario",
                lat: 42.9849,
                lon: -81.2453
            )
        ]
    }

}
