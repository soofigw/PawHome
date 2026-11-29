//
//  Sighting.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import Foundation
import SwiftData
import CoreLocation

@Model
final class Sighting {

    var id: UUID
    var date: Date
    var latitude: Double
    var longitude: Double
    var address: String
    var notes: String
    var direction: String?

    @Attribute(.externalStorage)
    var photoData: Data?

    var petReport: PetReport?

    init(
        date: Date = .now,
        latitude: Double,
        longitude: Double,
        address: String = "",
        notes: String = "",
        direction: String? = nil,
        photoData: Data? = nil
    ) {
        self.id = UUID()
        self.date = date
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.notes = notes
        self.direction = direction
        self.photoData = photoData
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
