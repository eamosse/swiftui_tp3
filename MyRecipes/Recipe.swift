//
//  Recipe.swift
//  MyRecipes — Séance 1
//
//  Modèle de données : Recipe, Ingredient, Difficulty.
//

import Foundation

// MARK: - Difficulty

enum Difficulty: String, CaseIterable, Identifiable, Codable {
    case easy   = "Facile"
    case medium = "Moyen"
    case hard   = "Difficile"

    var id: String { rawValue }

    var iconName: String {
        switch self {
        case .easy:   return "leaf"
        case .medium: return "flame"
        case .hard:   return "bolt"
        }
    }
}

// MARK: - Ingredient

struct Ingredient: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var name: String
    var quantity: Double
    var unit: String

    var displayText: String {
        let formattedQty = quantity.truncatingRemainder(dividingBy: 1) == 0
            ? String(Int(quantity))
            : String(format: "%.1f", quantity)
        return "\(formattedQty) \(unit) de \(name)"
    }
}

// MARK: - Recipe

struct Recipe: Identifiable, Hashable, Codable {
    var id: UUID = UUID()
    var title: String
    var summary: String
    var durationMinutes: Int
    var servings: Int
    var imageName: String
    var difficulty: Difficulty
    var ingredients: [Ingredient]
    var steps: [String]
    var isFavorite: Bool = false

    var quickInfo: String {
        "\(durationMinutes) min · \(servings) pers."
    }
}
