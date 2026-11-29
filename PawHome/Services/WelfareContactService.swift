//
//  WelfareContactService.swift
//  PawHome
//
//  Created by Sofia on 29/11/26.
//
import Foundation

enum WelfareContactService {

    // MARK: - Official Contacts

    static let whatsAppNumber = "528718996509"
    static let citizenServiceNumber = "073"

    // MARK: - WhatsApp Message

    static func reportMessage(
        for report: WelfareReport
    ) -> String {

        let date = report.createdAt.formatted(
            date: .long,
            time: .shortened
        )

        let mapsURL =
            "https://www.google.com/maps?q=\(report.latitude),\(report.longitude)"

        return """
        Hola, quisiera solicitar apoyo para una situación de bienestar animal en Torreón.

        Tipo de situación: \(report.type.title)
        Animal: \(report.species.title)
        Fecha de registro: \(date)

        Descripción:
        \(report.notes)

        Ubicación: \(report.address)

        Mapa: \(mapsURL)

        Agradezco su atención y apoyo.

        Reporte generado desde PawHome.
        """
    }

    // MARK: - WhatsApp URL

    static func whatsAppURL(
        for report: WelfareReport
    ) -> URL? {

        var components = URLComponents()

        components.scheme = "https"
        components.host = "wa.me"
        components.path = "/\(whatsAppNumber)"

        components.queryItems = [
            URLQueryItem(
                name: "text",
                value: reportMessage(for: report)
            )
        ]

        return components.url
    }

    // MARK: - Phone URL

    static var phoneURL: URL? {

        URL(
            string: "tel:\(citizenServiceNumber)"
        )
    }
}
