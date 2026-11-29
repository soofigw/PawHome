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

    @Attribute(.unique)
    var id: UUID

    var date: Date

    // MARK: - Location

    var latitude: Double
    var longitude: Double
    var address: String

    // MARK: - Information

    var notes: String
    var direction: String?

    @Attribute(.externalStorage)
    var photoData: Data?

    // MARK: - Temporary Care

    var isInTemporaryCare: Bool = false

    // MARK: - Contact Information

    var contactName: String = ""
    var phoneNumber: String = ""
    var allowsCalls: Bool = false
    var allowsWhatsApp: Bool = false

    // MARK: - Relationship

    var petReport: PetReport?

    // MARK: - Initialization

    init(
        date: Date = .now,
        latitude: Double,
        longitude: Double,
        address: String = "",
        notes: String = "",
        direction: String? = nil,
        photoData: Data? = nil,
        petReport: PetReport? = nil,
        isInTemporaryCare: Bool = false,
        contactName: String = "",
        phoneNumber: String = "",
        allowsCalls: Bool = false,
        allowsWhatsApp: Bool = false
    ) {

        self.id = UUID()
        self.date = date

        self.latitude = latitude
        self.longitude = longitude
        self.address = address

        self.notes = notes
        self.direction = direction
        self.photoData = photoData

        self.petReport = petReport

        self.isInTemporaryCare = isInTemporaryCare
        self.contactName = contactName
        self.phoneNumber = phoneNumber
        self.allowsCalls = allowsCalls
        self.allowsWhatsApp = allowsWhatsApp
    }

    // MARK: - Computed Properties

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

    var statusTitle: String {
        isInTemporaryCare
            ? "Bajo resguardo"
            : "Avistada"
    }

    var normalizedPhoneNumber: String {
        phoneNumber.filter {
            "0123456789".contains($0)
        }
    }

    var hasContact: Bool {
        normalizedPhoneNumber.count == 10
    }

    var callURL: URL? {
        guard allowsCalls, hasContact else {
            return nil
        }

        return URL(
            string: "tel:+52\(normalizedPhoneNumber)"
        )
    }

    var whatsAppURL: URL? {
        guard allowsWhatsApp, hasContact else {
            return nil
        }

        return URL(
            string: "https://wa.me/52\(normalizedPhoneNumber)"
        )
    }
}
