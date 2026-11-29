import Foundation
import SwiftData

enum SampleData {

    @MainActor
    static func seedIfNeeded(
        context: ModelContext
    ) throws {

        let descriptor = FetchDescriptor<PetReport>()
        let existingReports = try context.fetchCount(descriptor)

        guard existingReports == 0 else {
            return
        }

        // MARK: - Lost Dog

        let luna = PetReport(
            name: "Luna",
            reportType: .lost,
            species: .dog,
            breed: "Golden Retriever",
            sex: .female,
            size: .large,
            color: "Dorado",
            age: "3 años",
            notes: "Se perdió durante un paseo.",
            distinctiveFeatures: "Collar rojo",
            behavior: "Amigable, responde a su nombre.",
            incidentDate: Calendar.current.date(
                byAdding: .day,
                value: -3,
                to: .now
            ) ?? .now,
            latitude: 25.5500,
            longitude: -103.4200,
            address: "Colonia Los Ángeles, Torreón",
            searchRadius: 1000,
            reward: 2000,
            isOwnReport: false
        )

        luna.sightings.append(
            Sighting(
                latitude: 25.5530,
                longitude: -103.4180,
                address: "Torreón, Coahuila",
                notes: "Vista caminando cerca de un parque."
            )
        )

        luna.frequentPlaces.append(
            FrequentPlace(
                name: "Parque de la colonia",
                latitude: 25.5515,
                longitude: -103.4190,
                notes: "Acostumbra pasear por las tardes."
            )
        )

        // MARK: - Lost Cat

        let milo = PetReport(
            name: "Milo",
            reportType: .lost,
            species: .cat,
            breed: "Doméstico",
            sex: .male,
            size: .small,
            color: "Naranja",
            age: "2 años",
            notes: "Salió de casa y no regresó.",
            distinctiveFeatures: "Pecho blanco",
            behavior: "Tímido con desconocidos.",
            incidentDate: Calendar.current.date(
                byAdding: .day,
                value: -1,
                to: .now
            ) ?? .now,
            latitude: 25.5420,
            longitude: -103.4320,
            address: "Zona Centro, Torreón",
            searchRadius: 500,
            isOwnReport: false
        )

        // MARK: - Found Dog

        let foundDog = PetReport(
            reportType: .found,
            species: .dog,
            breed: "Mestizo",
            sex: .male,
            size: .medium,
            color: "Café y blanco",
            notes: "Encontrado caminando solo.",
            distinctiveFeatures: "Mancha blanca en el pecho",
            behavior: "Tranquilo y amigable.",
            latitude: 25.5600,
            longitude: -103.4050,
            address: "Torreón, Coahuila",
            isOwnReport: false,
            isInTemporaryCare: true
        )

        // MARK: - Reunited Pet

        let max = PetReport(
            name: "Max",
            reportType: .lost,
            species: .dog,
            breed: "Mestizo",
            sex: .male,
            size: .medium,
            color: "Negro",
            notes: "Regresó con su familia.",
            incidentDate: Calendar.current.date(
                byAdding: .day,
                value: -5,
                to: .now
            ) ?? .now,
            latitude: 25.5350,
            longitude: -103.4250,
            address: "Torreón, Coahuila",
            isOwnReport: false
        )

        max.markAsReunited()

        // MARK: - Insert Reports

        context.insert(luna)
        context.insert(milo)
        context.insert(foundDog)
        context.insert(max)

        try context.save()
    }
}
