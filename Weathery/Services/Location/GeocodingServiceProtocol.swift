//
//  GeocodingServiceProtocol.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation
import CoreLocation

protocol GeocodingServiceProtocol {
    func getCoordinates(for location: String) async throws -> CLLocationCoordinate2D
}
