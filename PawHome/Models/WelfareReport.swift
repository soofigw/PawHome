//
//  WelfareReport.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//

import Foundation
import SwiftData
import CoreLocation

@Model
final class WelfareReport {

    @Attribute(.unique)
    var id: UUID

    var type: WelfareType
    var status: WelfareStatus
    var species: PetSpecies
    var notes: String

    var latitude: Double
    var longitude: Double
    var address: String

    @Attribute(.externalStorage)
    var photos: [Data]

    var createdAt: Date
    var updatedAt: Date
    var reportedAt: Date?

    init(
        type: WelfareType,
        species: PetSpecies,
        notes: String,
        latitude: Double,
        longitude: Double,
        address: String = "",
        photos: [Data] = []
    ) {
        self.id = UUID()
        self.type = type
        self.status = .pending
        self.species = species
        self.notes = notes

        self.latitude = latitude
        self.longitude = longitude
        self.address = address

        self.photos = photos
        self.createdAt = .now
        self.updatedAt = .now
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: latitude,
            longitude: longitude
        )
    }

    var primaryPhoto: Data? {
        photos.first
    }

    func markAsReported() {
        status = .reported
        reportedAt = .now
        updatedAt = .now
    }

    func markAsResolved() {
        status = .resolved
        updatedAt = .now
    }
}
