//
//  LocationInfo.swift
//  Weathery
//
//  Created by Vincent Villalta on 29/9/25.
//

import Foundation

struct LocationInfo: Codable, Equatable, Hashable {
    let name: String
    let country: String
    let region: String?
    let latitude: Double
    let longitude: Double
    let timezone: String?

    init(name: String, country: String, region: String? = nil, latitude: Double, longitude: Double, timezone: String? = nil) {
        self.name = name
        self.country = country
        self.region = region
        self.latitude = latitude
        self.longitude = longitude
        self.timezone = timezone
    }
}
