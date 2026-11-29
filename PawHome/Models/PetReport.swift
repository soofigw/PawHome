//
//  PetReport.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//

import Foundation
import SwiftData
import CoreLocation

@Model
final class PetReport {

    // MARK: - Identification

    @Attribute(.unique)
    var id: UUID

    var name: String
    var reportType: ReportType
    var status: ReportStatus

    // MARK: - Pet Information

    var species: PetSpecies
    var breed: String
    var sex: PetSex
    var size: PetSize
    var color: String
    var age: String
    var notes: String
    var distinctiveFeatures: String
    var behavior: String
    var medicalInformation: String

    // MARK: - Dates

    var createdAt: Date
    var updatedAt: Date
    var incidentDate: Date
    var reunitedAt: Date?

    // MARK: - Location

    var latitude: Double
    var longitude: Double
    var address: String
    var searchRadius: Double

    // MARK: - Multimedia

    @Attribute(.externalStorage)
    var photos: [Data]

    @Attribute(.externalStorage)
    var audioData: Data?

    var audioDuration: Double

    // MARK: - Additional Information

    var reward: Double?
    var currencyCode: String
    var isFavorite: Bool
    var isOwnReport: Bool
    var alertsEnabled: Bool
    var isInTemporaryCare: Bool

    // MARK: - Relationships

    @Relationship(
        deleteRule: .cascade,
        inverse: \Sighting.petReport
    )
    var sightings: [Sighting] = []

    @Relationship(
        deleteRule: .cascade,
        inverse: \FrequentPlace.petReport
    )
    var frequentPlaces: [FrequentPlace] = []

    @Relationship(
        deleteRule: .cascade,
        inverse: \Contact.petReport
    )
    var contacts: [Contact] = []

    // MARK: - Initializer

    init(
        name: String = "",
        reportType: ReportType = .lost,
        species: PetSpecies = .dog,
        breed: String = "",
        sex: PetSex = .unknown,
        size: PetSize = .unknown,
        color: String = "",
        age: String = "",
        notes: String = "",
        distinctiveFeatures: String = "",
        behavior: String = "",
        medicalInformation: String = "",
        incidentDate: Date = .now,
        latitude: Double,
        longitude: Double,
        address: String = "",
        searchRadius: Double = 1000,
        photos: [Data] = [],
        audioData: Data? = nil,
        audioDuration: Double = 0,
        reward: Double? = nil,
        currencyCode: String = "MXN",
        isOwnReport: Bool = true,
        isInTemporaryCare: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.reportType = reportType
        self.status = .active

        self.species = species
        self.breed = breed
        self.sex = sex
        self.size = size
        self.color = color
        self.age = age
        self.notes = notes
        self.distinctiveFeatures = distinctiveFeatures
        self.behavior = behavior
        self.medicalInformation = medicalInformation

        self.createdAt = .now
        self.updatedAt = .now
        self.incidentDate = incidentDate

        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.searchRadius = searchRadius

        self.photos = photos
        self.audioData = audioData
        self.audioDuration = audioDuration

        self.reward = reward
        self.currencyCode = currencyCode
        self.isFavorite = false
        self.isOwnReport = isOwnReport
        self.alertsEnabled = reportType == .lost
        self.isInTemporaryCare = isInTemporaryCare
    }

    // MARK: - Computed Properties

    var displayName: String {
        name.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
            ? species.title + " sin identificar"
            : name
    }

    var primaryPhoto: Data? {
        photos.first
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

    var daysMissing: Int {
        guard reportType == .lost else { return 0 }

        let calendar = Calendar.current

        let start = calendar.startOfDay(
            for: incidentDate
        )

        let end = calendar.startOfDay(
            for: reunitedAt ?? Date()
        )

        let days = calendar.dateComponents(
            [.day],
            from: start,
            to: end
        ).day ?? 0

        return max(0, days)
    }

    var latestSighting: Sighting? {
        sightings.max {
            $0.date < $1.date
        }
    }

    var primaryContact: Contact? {
        contacts.first {
            $0.isPrimary
        } ?? contacts.first
    }

    var isActive: Bool {
        status == .active
    }

    var hasAudio: Bool {
        audioData != nil
    }
    
    var hasSightings: Bool {
        !sightings.isEmpty
    }

    var isCurrentlyInTemporaryCare: Bool {

        guard status == .active else {
            return false
        }

        if reportType == .found {
            return isInTemporaryCare
        }

        return latestSighting?.isInTemporaryCare ?? false
    }

    var isCurrentlySighted: Bool {

        guard status == .active else {
            return false
        }

        if reportType == .found {
            return !isInTemporaryCare
        }

        return hasSightings &&
            !isCurrentlyInTemporaryCare
    }
    
    // MARK: - Search Area

    var hasActiveSearchArea: Bool {

        reportType == .lost &&
        status == .active &&
        !isCurrentlyInTemporaryCare
    }

    var searchCenterCoordinate: CLLocationCoordinate2D {

        if reportType == .lost,
           let latestSighting {

            return latestSighting.coordinate
        }

        return coordinate
    }

    var searchCenterLocation: CLLocation {

        CLLocation(
            latitude: searchCenterCoordinate.latitude,
            longitude: searchCenterCoordinate.longitude
        )
    }

    // MARK: - Methods

    func distance(from userLocation: CLLocation) -> Double {
        location.distance(from: userLocation)
    }

    func toggleFavorite() {
        isFavorite.toggle()
        updatedAt = .now
    }

    func markAsReunited() {
        status = .reunited
        reunitedAt = .now
        alertsEnabled = false
        updatedAt = .now
    }

    func closeReport() {
        status = .closed
        alertsEnabled = false
        updatedAt = .now
    }

    func reopenReport() {
        status = .active
        reunitedAt = nil
        alertsEnabled = reportType == .lost
        updatedAt = .now
    }
}
