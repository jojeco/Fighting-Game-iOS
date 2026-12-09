//
//  Fighter.swift
//  Fighting Game
//
//  Created by Jordan Coomber on 2025-01-17.
//

import Foundation

// MARK: - Fighter

struct Fighter: Identifiable, Equatable {
    let id: UUID
    var name: String
    var maxHealth: Int
    var currentHealth: Int
    var attackPower: Int
    var defense: Int

    /// Health as a fraction in 0...1, safe against zero maxHealth.
    var healthFraction: Double {
        guard maxHealth > 0 else { return 0 }
        return min(1, max(0, Double(currentHealth) / Double(maxHealth)))
    }

    var isKnockedOut: Bool {
        currentHealth <= 0
    }
}

// MARK: - MoveType

enum MoveType: String, CaseIterable {
    case jab    = "Jab"
    case heavy  = "Heavy"
    case block  = "Block"

    /// Multiplier applied to the attacker's attackPower.
    var damageMultiplier: Double {
        switch self {
        case .jab:   return 0.75  // fast, low damage
        case .heavy: return 1.5   // slow, high damage
        case .block: return 0.0   // no damage; defender takes reduced incoming
        }
    }

    var displayName: String {
        switch self {
        case .jab:   return "Jab (fast)"
        case .heavy: return "Heavy (slow)"
        case .block: return "Block"
        }
    }
}

// MARK: - CombatEngine

struct CombatEngine {

    /// Returns damage dealt after factoring in move multiplier, a random roll, and defender defense.
    /// Minimum 1 so an attack always registers (unless blocked).
    static func damage(attacker: Fighter, defender: Fighter, move: MoveType, roll: Int) -> Int {
        guard move != .block else { return 0 }
        let raw = Int(Double(attacker.attackPower) * move.damageMultiplier) + roll - defender.defense
        return max(1, raw)
    }

    /// Returns a copy of `fighter` with currentHealth reduced by `damage`, clamped to 0...maxHealth.
    static func applying(_ damage: Int, to fighter: Fighter) -> Fighter {
        var copy = fighter
        copy.currentHealth = min(fighter.maxHealth, max(0, fighter.currentHealth - damage))
        return copy
    }

    /// Two pre-built fighters with distinct stat profiles.
    static let roster: [Fighter] = [
        Fighter(
            id: UUID(),
            name: "Striker",
            maxHealth: 80,
            currentHealth: 80,
            attackPower: 18,
            defense: 4
        ),
        Fighter(
            id: UUID(),
            name: "Tank",
            maxHealth: 120,
            currentHealth: 120,
            attackPower: 10,
            defense: 10
        )
    ]
}
