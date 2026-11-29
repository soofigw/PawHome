//
//  FrequentPlace.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//

import Foundation
import SwiftData
import CoreLocation

@Model
final class FrequentPlace {

    var id: UUID
    var name: String
    var latitude: Double
    var longitude: Double
    var address: String
    var notes: String
    var createdAt: Date

    var petReport: PetReport?

    init(
        name: String,
        latitude: Double,
        longitude: Double,
        address: String = "",
        notes: String = ""
    ) {
        self.id = UUID()
        self.name = name
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.notes = notes
        self.createdAt = .now
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }

    var location: CLLocation {
        CLLocation(
            latitude: latitude,
            longitude: longitude
        )
    }
}
