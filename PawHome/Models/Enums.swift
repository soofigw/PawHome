//
//  Enums.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import Foundation

// MARK: - Report Type

enum ReportType: String, Codable, CaseIterable, Identifiable {
    case lost
    case found

    var id: String { rawValue }

    var title: String {
        switch self {
        case .lost: return "Perdida"
        case .found: return "Encontrada"
        }
    }
}

// MARK: - Pet Species

enum PetSpecies: String, Codable, CaseIterable, Identifiable {
    case dog
    case cat
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dog: return "Perro"
        case .cat: return "Gato"
        case .other: return "Otro"
        }
    }
}

// MARK: - Pet Sex

enum PetSex: String, Codable, CaseIterable, Identifiable {
    case male
    case female
    case unknown

    var id: String { rawValue }

    var title: String {
        switch self {
        case .male: return "Macho"
        case .female: return "Hembra"
        case .unknown: return "Desconocido"
        }
    }
}

// MARK: - Pet Size

enum PetSize: String, Codable, CaseIterable, Identifiable {
    case small
    case medium
    case large
    case unknown

    var id: String { rawValue }

    var title: String {
        switch self {
        case .small: return "Pequeño"
        case .medium: return "Mediano"
        case .large: return "Grande"
        case .unknown: return "Desconocido"
        }
    }
}

// MARK: - Report Status

enum ReportStatus: String, Codable, CaseIterable, Identifiable {
    case active
    case reunited
    case closed

    var id: String { rawValue }

    var title: String {
        switch self {
        case .active: return "Activo"
        case .reunited: return "De vuelta en casa"
        case .closed: return "Cerrado"
        }
    }
}

// MARK: - Welfare Type

enum WelfareType: String, Codable, CaseIterable, Identifiable {
    case injured
    case sick
    case abandoned
    case abuse
    case danger
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .injured: return "Animal herido"
        case .sick: return "Animal enfermo"
        case .abandoned: return "Animal abandonado"
        case .abuse: return "Maltrato animal"
        case .danger: return "Animal en peligro"
        case .other: return "Otra situación"
        }
    }
}

// MARK: - Welfare Status

enum WelfareStatus: String, Codable, CaseIterable, Identifiable {
    case pending
    case reported
    case resolved

    var id: String { rawValue }

    var title: String {
        switch self {
        case .pending: return "Pendiente"
        case .reported: return "Reportado"
        case .resolved: return "Resuelto"
        }
    }
}
// MARK: - Report Filter

enum ReportFilter: String, CaseIterable, Identifiable {
    case all
    case lost
    case found

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "Todas"
        case .lost: return "Perdidas"
        case .found: return "Encontradas"
        }
    }
}

// MARK: - Species Filter

enum SpeciesFilter: String, CaseIterable, Identifiable {
    case all
    case dogs
    case cats
    case others

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "Todas"
        case .dogs: return "Perros"
        case .cats: return "Gatos"
        case .others: return "Otros"
        }
    }
}
