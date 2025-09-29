//
//  SimpleGeocodingService.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation
import CoreLocation
import MapKit

final class GeocodingService: GeocodingServiceProtocol {
    func getCoordinates(for location: String) async throws -> CLLocationCoordinate2D {
        if #available(iOS 26.0, *) {
            guard let request = MKGeocodingRequest(addressString: location) else {
                throw LocationError.invalidLocation(location)
            }
            
            let items = try await request.mapItems
            let coordinate: CLLocationCoordinate2D
            guard let coordinates = items.first?.location.coordinate else {
                throw LocationError.invalidLocation(location)
            }
            return coordinates
        } else {
            return try await SimpleGeocodingService().getCoordinates(for: location)
        }
    }
}

fileprivate class SimpleGeocodingService: GeocodingServiceProtocol {
    func getCoordinates(for location: String) async throws -> CLLocationCoordinate2D {
        return try await withCheckedThrowingContinuation { continuation in
            let geocoder = CLGeocoder()
            geocoder.geocodeAddressString(location) { placemarks, error in
                if let error = error {
                    continuation.resume(throwing: WeatherError.invalidLocation(location))
                    return
                }
                
                guard let placemark = placemarks?.first,
                      let coordinate = placemark.location?.coordinate else {
                    continuation.resume(throwing: WeatherError.invalidLocation(location))
                    return
                }
                
                continuation.resume(returning: coordinate)
            }
        }
    }
}
