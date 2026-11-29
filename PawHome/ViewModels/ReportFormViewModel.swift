//
//  ReportFormViewModel.swift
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
final class ReportFormViewModel {

    // MARK: - Report Information

    var reportType: ReportType = .lost
    var name = ""
    var species: PetSpecies = .dog
    var breed = ""
    var sex: PetSex = .unknown
    var size: PetSize = .unknown
    var color = ""
    var age = ""

    // MARK: - Description

    var notes = ""
    var distinctiveFeatures = ""
    var behavior = ""
    var medicalInformation = ""

    // MARK: - Date and Location

    var incidentDate = Date()
    var address = ""
    var latitude: Double?
    var longitude: Double?
    var searchRadius: Double = 1000

    // MARK: - Multimedia

    var photos: [Data] = []
    var audioData: Data?
    var audioDuration: Double = 0

    // MARK: - Additional Information

    var rewardText = ""
    var isInTemporaryCare = false

    // MARK: - Contact Information

    var contactName = ""
    var phoneNumber = ""
    var alternativePhoneNumber = ""
    var allowsCalls = true
    var allowsWhatsApp = true

    // MARK: - Form State

    var errorMessage: String?
    var showSuccess = false

    // MARK: - Computed Properties

    var isLostReport: Bool {
        reportType == .lost
    }

    var normalizedPhone: String {
        phoneNumber.filter { $0.isNumber }
    }

    var normalizedAlternativePhone: String {
        alternativePhoneNumber.filter { $0.isNumber }
    }

    var rewardAmount: Double? {
        let value = rewardText
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: ",", with: ".")

        return Double(value)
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

        if isLostReport && clean(name).isEmpty {
            errorMessage = "Ingresa el nombre de tu mascota."
            return false
        }

        if photos.isEmpty {
            errorMessage = "Agrega al menos una fotografía."
            return false
        }

        if clean(color).isEmpty {
            errorMessage = "Ingresa el color de la mascota."
            return false
        }

        if clean(notes).isEmpty {
            errorMessage = "Agrega una descripción de la situación."
            return false
        }

        if incidentDate > Date() {
            errorMessage = "La fecha no puede ser posterior a la actual."
            return false
        }

        if clean(address).isEmpty || !hasLocation {
            errorMessage = "Selecciona la ubicación de la mascota."
            return false
        }

        if clean(contactName).isEmpty {
            errorMessage = "Ingresa el nombre del contacto."
            return false
        }

        if normalizedPhone.count != 10 {
            errorMessage = "Ingresa un teléfono válido de 10 dígitos."
            return false
        }

        if !normalizedAlternativePhone.isEmpty &&
            normalizedAlternativePhone.count != 10 {

            errorMessage = "El teléfono alternativo debe tener 10 dígitos."
            return false
        }

        if !allowsCalls && !allowsWhatsApp {
            errorMessage = "Selecciona al menos un método de contacto."
            return false
        }

        if isLostReport && !clean(rewardText).isEmpty {

            guard let amount = rewardAmount,
                  amount.isFinite,
                  amount >= 0 else {

                errorMessage = "Ingresa una recompensa válida."
                return false
            }
        }

        return true
    }

    // MARK: - Save Report

    @discardableResult
    func saveReport(context: ModelContext) -> Bool {

        guard validate(),
              let latitude,
              let longitude else {
            return false
        }

        let report = PetReport(
            name: clean(name),
            reportType: reportType,
            species: species,
            breed: clean(breed),
            sex: sex,
            size: size,
            color: clean(color),
            age: clean(age),
            notes: clean(notes),
            distinctiveFeatures: clean(distinctiveFeatures),
            behavior: clean(behavior),
            medicalInformation: clean(medicalInformation),
            incidentDate: incidentDate,
            latitude: latitude,
            longitude: longitude,
            address: clean(address),
            searchRadius: searchRadius,
            photos: photos,
            audioData: isLostReport ? audioData : nil,
            audioDuration: isLostReport ? audioDuration : 0,
            reward: isLostReport ? rewardAmount : nil,
            isOwnReport: true,
            isInTemporaryCare: !isLostReport && isInTemporaryCare
        )

        let primaryContact = Contact(
            name: clean(contactName),
            phoneNumber: normalizedPhone,
            allowsCalls: allowsCalls,
            allowsWhatsApp: allowsWhatsApp,
            isPrimary: true
        )

        report.contacts.append(primaryContact)

        if !normalizedAlternativePhone.isEmpty {

            let alternativeContact = Contact(
                name: "Contacto alternativo",
                phoneNumber: normalizedAlternativePhone,
                allowsCalls: allowsCalls,
                allowsWhatsApp: allowsWhatsApp
            )

            report.contacts.append(alternativeContact)
        }

        context.insert(report)

        do {
            try context.save()
            showSuccess = true
            return true

        } catch {
            context.delete(report)
            errorMessage = "No se pudo guardar la publicación. Inténtalo nuevamente."
            return false
        }
    }

    // MARK: - Reset Form

    func reset() {

        name = ""
        species = .dog
        breed = ""
        sex = .unknown
        size = .unknown
        color = ""
        age = ""

        notes = ""
        distinctiveFeatures = ""
        behavior = ""
        medicalInformation = ""

        incidentDate = .now
        address = ""
        latitude = nil
        longitude = nil
        searchRadius = 1000

        photos = []
        audioData = nil
        audioDuration = 0

        rewardText = ""
        isInTemporaryCare = false

        contactName = ""
        phoneNumber = ""
        alternativePhoneNumber = ""
        allowsCalls = true
        allowsWhatsApp = true

        errorMessage = nil
        showSuccess = false
    }
    
    // MARK: - Load Existing Report

    func loadReport(_ report: PetReport) {

        reset()

        reportType = report.reportType

        name = report.name
        species = report.species
        breed = report.breed
        sex = report.sex
        size = report.size
        color = report.color
        age = report.age

        notes = report.notes
        distinctiveFeatures = report.distinctiveFeatures
        behavior = report.behavior
        medicalInformation = report.medicalInformation

        incidentDate = report.incidentDate
        address = report.address
        latitude = report.latitude
        longitude = report.longitude
        searchRadius = report.searchRadius

        photos = report.photos
        audioData = report.audioData
        audioDuration = report.audioDuration

        if let reward = report.reward {
            rewardText = String(reward)
        } else {
            rewardText = ""
        }

        isInTemporaryCare = report.isInTemporaryCare

        if let contact = report.primaryContact {
            contactName = contact.name
            phoneNumber = contact.phoneNumber
            allowsCalls = contact.allowsCalls
            allowsWhatsApp = contact.allowsWhatsApp

            alternativePhoneNumber = report.contacts.first {
                $0.id != contact.id
            }?.phoneNumber ?? ""
        }
    }
    
    // MARK: - Update Existing Report

    @discardableResult
    func updateReport(
        _ report: PetReport,
        context: ModelContext
    ) -> Bool {

        guard report.isOwnReport else {
            errorMessage = "No puedes editar esta publicación."
            return false
        }

        guard validate(),
              let latitude,
              let longitude else {
            return false
        }

        // Update pet information

        report.name = clean(name)
        report.species = species
        report.breed = clean(breed)
        report.sex = sex
        report.size = size
        report.color = clean(color)
        report.age = clean(age)

        // Update description

        report.notes = clean(notes)
        report.distinctiveFeatures = clean(distinctiveFeatures)
        report.behavior = clean(behavior)
        report.medicalInformation = clean(medicalInformation)

        // Update location

        report.incidentDate = incidentDate
        report.address = clean(address)
        report.latitude = latitude
        report.longitude = longitude
        report.searchRadius = searchRadius

        // Update multimedia

        report.photos = photos
        report.audioData = isLostReport ? audioData : nil
        report.audioDuration = isLostReport ? audioDuration : 0

        // Update additional information

        report.reward = isLostReport ? rewardAmount : nil
        report.isInTemporaryCare =
            !isLostReport && isInTemporaryCare

        report.updatedAt = .now

        // Replace contact information

        let previousContacts = report.contacts

        report.contacts.removeAll()

        for contact in previousContacts {
            context.delete(contact)
        }

        let primaryContact = Contact(
            name: clean(contactName),
            phoneNumber: normalizedPhone,
            allowsCalls: allowsCalls,
            allowsWhatsApp: allowsWhatsApp,
            isPrimary: true
        )

        report.contacts.append(primaryContact)

        if !normalizedAlternativePhone.isEmpty {

            let alternativeContact = Contact(
                name: "Contacto alternativo",
                phoneNumber: normalizedAlternativePhone,
                allowsCalls: allowsCalls,
                allowsWhatsApp: allowsWhatsApp
            )

            report.contacts.append(alternativeContact)
        }

        do {
            try context.save()
            showSuccess = true
            return true

        } catch {
            context.rollback()
            errorMessage = "No se pudieron guardar los cambios."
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
