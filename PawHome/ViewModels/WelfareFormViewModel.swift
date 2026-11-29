//
//  WelfareFormViewModel.swift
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
final class WelfareFormViewModel {

    // MARK: - Report Information

    var type: WelfareType = .injured
    var species: PetSpecies = .dog

    var notes = ""

    // MARK: - Location

    var latitude: Double?
    var longitude: Double?
    var address = ""

    // MARK: - Multimedia

    var photos: [Data] = []

    // MARK: - Form State

    var errorMessage: String?
    var showSuccess = false

    // MARK: - Computed Properties

    var hasLocation: Bool {

        guard let latitude,
              let longitude else {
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

        if clean(notes).isEmpty {

            errorMessage =
                "Describe la situación del animal."

            return false
        }

        if !hasLocation || clean(address).isEmpty {

            errorMessage =
                "Selecciona la ubicación del animal."

            return false
        }

        return true
    }

    // MARK: - Save Report

    @discardableResult
    func saveReport(
        context: ModelContext
    ) -> Bool {

        guard validate(),
              let latitude,
              let longitude else {
            return false
        }

        let report = WelfareReport(
            type: type,
            species: species,
            notes: clean(notes),
            latitude: latitude,
            longitude: longitude,
            address: clean(address),
            photos: photos
        )

        context.insert(report)

        do {

            try context.save()

            showSuccess = true

            return true

        } catch {

            context.delete(report)

            errorMessage =
                "No se pudo guardar el reporte."

            return false
        }
    }

    // MARK: - Load Existing Report

    func loadReport(_ report: WelfareReport) {

        type = report.type
        species = report.species
        notes = report.notes

        latitude = report.latitude
        longitude = report.longitude
        address = report.address

        photos = report.photos

        errorMessage = nil
        showSuccess = false
    }

    // MARK: - Update Report

    @discardableResult
    func updateReport(
        _ report: WelfareReport,
        context: ModelContext
    ) -> Bool {

        guard validate(),
              let latitude,
              let longitude else {
            return false
        }

        report.type = type
        report.species = species
        report.notes = clean(notes)

        report.latitude = latitude
        report.longitude = longitude
        report.address = clean(address)

        report.photos = photos
        report.updatedAt = .now

        do {

            try context.save()

            showSuccess = true

            return true

        } catch {

            context.rollback()

            errorMessage =
                "No se pudieron guardar los cambios."

            return false
        }
    }

    // MARK: - Reset Form

    func reset() {

        type = .injured
        species = .dog

        notes = ""

        latitude = nil
        longitude = nil
        address = ""

        photos = []

        errorMessage = nil
        showSuccess = false
    }

    // MARK: - Helpers

    private func clean(
        _ value: String
    ) -> String {

        value.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
    }
}
