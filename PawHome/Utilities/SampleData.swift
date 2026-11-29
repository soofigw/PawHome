import Foundation
import SwiftData

enum SampleData {

    // MARK: - Remove Demo Reports

    @MainActor
    static func removeDemoReports(
        context: ModelContext
    ) throws {

        let descriptor = FetchDescriptor<PetReport>()
        let reports = try context.fetch(descriptor)

        for report in reports where !report.isOwnReport {
            context.delete(report)
        }

        do {

            try context.save()

        } catch {

            context.rollback()
            throw error
        }
    }
}
