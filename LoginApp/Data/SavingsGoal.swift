//
//  Untitled.swift
//  LoginApp
//
//  Created by Turno Mananas on 09/12/2026.
//
import Foundation

struct SavingsGoal: Codable{
    let id: String
    let userId: String
    var title:String
    var savings : Double
    var objective: Double
    var creationDate: Date
    var progress: Float {
            guard objective > 0 else { return 0 }
            return min(max(Float(savings / objective), 0), 1)
        }
}
