//
//  ContentView.swift
//  Fighting Game
//
//  Created by Jordan Coomber on 2025-01-17.
//

import SwiftUI

struct ContentView: View {
    @State private var player: Fighter = CombatEngine.roster[0]
    @State private var opponent: Fighter = CombatEngine.roster[1]
    @State private var battleLog: [String] = ["Fight started! Choose your move."]
    @State private var roundNumber: Int = 0

    private var isGameOver: Bool {
        player.isKnockedOut || opponent.isKnockedOut
    }

    var body: some View {
        VStack(spacing: 16) {

            // Opponent health bar
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(opponent.name)
                        .font(.headline)
                    Spacer()
                    Text("\(opponent.currentHealth) / \(opponent.maxHealth) HP")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                ProgressView(value: opponent.healthFraction)
                    .tint(opponent.isKnockedOut ? .gray : .red)
            }
            .padding(.horizontal)

            Spacer()

            // Round label
            Text("Round \(roundNumber)")
                .font(.title3.bold())
                .foregroundColor(.secondary)

            Spacer()

            // Player health bar
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(player.name)
                        .font(.headline)
                    Spacer()
                    Text("\(player.currentHealth) / \(player.maxHealth) HP")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                ProgressView(value: player.healthFraction)
                    .tint(player.isKnockedOut ? .gray : .green)
            }
            .padding(.horizontal)

            // Move buttons
            HStack(spacing: 12) {
                ForEach(MoveType.allCases, id: \.self) { move in
                    Button(move.displayName) {
                        executeRound(playerMove: move)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isGameOver)
                }
            }
            .padding(.horizontal)

            // Battle log (last 3 lines)
            ScrollView {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(Array(battleLog.suffix(3).enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(.caption)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(8)
            }
            .frame(height: 80)
            .background(Color(.systemGray6))
            .cornerRadius(8)
            .padding(.horizontal)

            // Rematch button (shown when game is over)
            if isGameOver {
                Button("Rematch") {
                    resetGame()
                }
                .buttonStyle(.bordered)
                .padding(.bottom, 4)
            }
        }
        .padding(.vertical)
    }

    // MARK: - Game Logic

    private func executeRound(playerMove: MoveType) {
        roundNumber += 1
        var logLines: [String] = []

        // Player attacks opponent
        let playerRoll = Int.random(in: -2...2)
        let playerDmg = CombatEngine.damage(attacker: player, defender: opponent, move: playerMove, roll: playerRoll)
        opponent = CombatEngine.applying(playerDmg, to: opponent)

        if playerMove == .block {
            logLines.append("R\(roundNumber): \(player.name) blocked!")
        } else {
            logLines.append("R\(roundNumber): \(player.name) used \(playerMove.rawValue) → \(playerDmg) dmg to \(opponent.name)")
        }

        // Opponent counterattacks (only if still standing)
        if !opponent.isKnockedOut {
            let opponentMove = MoveType.allCases.randomElement() ?? .jab
            let opponentRoll = Int.random(in: -2...2)
            let opponentDmg = CombatEngine.damage(attacker: opponent, defender: player, move: opponentMove, roll: opponentRoll)
            player = CombatEngine.applying(opponentDmg, to: player)

            if opponentMove == .block {
                logLines.append("  \(opponent.name) blocked!")
            } else {
                logLines.append("  \(opponent.name) counters \(opponentMove.rawValue) → \(opponentDmg) dmg to \(player.name)")
            }
        }

        // KO check
        if opponent.isKnockedOut {
            logLines.append("\(opponent.name) is knocked out! \(player.name) wins!")
        } else if player.isKnockedOut {
            logLines.append("\(player.name) is knocked out! \(opponent.name) wins!")
        }

        battleLog.append(contentsOf: logLines)
    }

    private func resetGame() {
        player = CombatEngine.roster[0]
        opponent = CombatEngine.roster[1]
        roundNumber = 0
        battleLog = ["Rematch! Choose your move."]
    }
}

#Preview {
    ContentView()
}
