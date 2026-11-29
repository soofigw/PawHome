//
//  Contact.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//

import Foundation
import SwiftData

@Model
final class Contact {

    var id: UUID
    var name: String
    var phoneNumber: String
    var countryCode: String
    var allowsCalls: Bool
    var allowsWhatsApp: Bool
    var isPrimary: Bool

    var petReport: PetReport?

    init(
        name: String,
        phoneNumber: String,
        countryCode: String = "+52",
        allowsCalls: Bool = true,
        allowsWhatsApp: Bool = true,
        isPrimary: Bool = false
    ) {
        self.id = UUID()
        self.name = name
        self.phoneNumber = phoneNumber
        self.countryCode = countryCode
        self.allowsCalls = allowsCalls
        self.allowsWhatsApp = allowsWhatsApp
        self.isPrimary = isPrimary
    }

    var internationalPhoneNumber: String {
        countryCode + phoneNumber
    }

    var normalizedPhoneNumber: String {
        internationalPhoneNumber.filter {
            $0.isNumber
        }
    }

    var callURL: URL? {
        guard allowsCalls else { return nil }

        return URL(
            string: "tel:+\(normalizedPhoneNumber)"
        )
    }

    var whatsAppURL: URL? {
        guard allowsWhatsApp else { return nil }

        return URL(
            string: "https://wa.me/\(normalizedPhoneNumber)"
        )
    }
}
