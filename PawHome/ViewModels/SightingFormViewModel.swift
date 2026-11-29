//
//  SightingFormViewModel.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import Foundation
import SwiftData
import Observation
import CoreLocation

@MainActor
@Observable
final class SightingFormViewModel {

    // MARK: - Information

    var date = Date()
    var notes = ""
    var direction = ""
    var isInTemporaryCare = false

    // MARK: - Location

    var latitude: Double?
    var longitude: Double?
    var address = ""

    // MARK: - Multimedia

    var photoData: Data?

    // MARK: - Contact

    var contactName = ""
    var phoneNumber = ""
    var allowsCalls = true
    var allowsWhatsApp = true

    // MARK: - State

    var errorMessage: String?
    var showSuccess = false

    // MARK: - Computed Properties

    var normalizedPhone: String {
        phoneNumber.filter {
            "0123456789".contains($0)
        }
    }

    var hasLocation: Bool {

        guard let latitude, let longitude else {
            return false
        }

        return CLLocationCoordinate2DIsValid(
            CLLocationCoordinate2D(
                latitude: latitude,
                longitude: longitude
            )
        )
    }

    // MARK: - Validation

    func validate() -> Bool {

        errorMessage = nil

        guard date <= .now else {
            errorMessage = "La fecha no puede ser futura."
            return false
        }

        guard hasLocation,
              !clean(address).isEmpty else {

            errorMessage = "Selecciona la ubicación del avistamiento."
            return false
        }

        guard !clean(notes).isEmpty else {

            errorMessage = "Describe lo que ocurrió con la mascota."
            return false
        }

        if isInTemporaryCare ||
            !clean(phoneNumber).isEmpty ||
            !clean(contactName).isEmpty {

            guard !clean(contactName).isEmpty else {

                errorMessage = "Ingresa tu nombre."
                return false
            }

            guard normalizedPhone.count == 10 else {

                errorMessage = "Ingresa un número de teléfono de 10 dígitos."
                return false
            }

            guard allowsCalls || allowsWhatsApp else {

                errorMessage = "Selecciona al menos un método de contacto."
                return false
            }
        }

        return true
    }

    // MARK: - Save Sighting

    @discardableResult
    func saveSighting(
        for report: PetReport,
        context: ModelContext
    ) -> Bool {

        guard report.reportType == .lost,
              report.status == .active else {

            errorMessage = "Esta publicación ya no admite avistamientos."
            return false
        }

        guard validate(),
              let latitude,
              let longitude else {

            return false
        }

        let sighting = Sighting(
            date: date,
            latitude: latitude,
            longitude: longitude,
            address: clean(address),
            notes: clean(notes),
            direction: isInTemporaryCare || clean(direction).isEmpty
                ? nil
                : clean(direction),
            photoData: photoData,
            petReport: report,
            isInTemporaryCare: isInTemporaryCare,
            contactName: clean(contactName),
            phoneNumber: normalizedPhone,
            allowsCalls: !normalizedPhone.isEmpty && allowsCalls,
            allowsWhatsApp: !normalizedPhone.isEmpty && allowsWhatsApp
        )

        context.insert(sighting)

        report.updatedAt = .now

        do {

            try context.save()

            showSuccess = true

            return true

        } catch {

            context.rollback()

            errorMessage = "No se pudo guardar el avistamiento."

            return false
        }
    }

    // MARK: - Helpers

    private func clean(_ value: String) -> String {

        value.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }
}
