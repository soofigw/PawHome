//
//  AppTheme.swift
//  PawHome
//
//  Created by Sofia on 28/11/26.
//
import SwiftUI

enum AppTheme {

    // Brand colors
    static let primary = Color(
        red: 82 / 255,
        green: 121 / 255,
        blue: 96 / 255
    )

    static let secondary = Color(
        red: 168 / 255,
        green: 189 / 255,
        blue: 159 / 255
    )

    static let cream = Color(
        red: 250 / 255,
        green: 246 / 255,
        blue: 238 / 255
    )

    static let accent = Color(
        red: 229 / 255,
        green: 174 / 255,
        blue: 101 / 255
    )

    static let forest = Color(
        red: 40 / 255,
        green: 60 / 255,
        blue: 50 / 255
    )

    // Status colors
    static let lost = Color.red
    static let found = Color.blue
    static let reunited = Color.green
    static let sighting = Color.orange

    // Adaptive colors
    static let background = Color(.systemBackground)
    static let cardBackground = Color(.secondarySystemBackground)
    static let primaryText = Color.primary
    static let secondaryText = Color.secondary

    // Layout
    static let cornerRadius: CGFloat = 20
    static let spacing: CGFloat = 16
    static let padding: CGFloat = 20
}
