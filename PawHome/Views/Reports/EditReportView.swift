//
//  EditReportView.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import SwiftUI

struct EditReportView: View {

    let report: PetReport

    var body: some View {

        CreateReportView(
            editingReport: report,
            selectedReportType: .constant(
                report.reportType
            ),
            selectedTab: .constant(.profile)
        )
    }
}
