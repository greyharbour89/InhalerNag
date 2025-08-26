//
//  AsthmaActionPlan.swift
//  InhalerNag
//
//  Created by GitHub Copilot on 24/08/2025.
//

import Foundation
import SwiftUI

// Enum to represent the different asthma zones
enum AsthmaZone: String, Codable, CaseIterable {
    case green = "Green"
    case yellow = "Yellow"
    case red = "Red"

    var color: Color {
        switch self {
        case .green:
            return .green
        case .yellow:
            return .yellow
        case .red:
            return .red
        }
    }
}

// Struct to hold the user's asthma action plan
struct AsthmaActionPlan: Codable, Equatable {
    var personalBestPeakFlow: Int
    var greenZoneInstructions: String
    var yellowZoneInstructions: String
    var redZoneInstructions: String

    // Default initialiser
    init(personalBestPeakFlow: Int = 500,
         greenZoneInstructions: String = "No symptoms. Take your preventer inhaler as usual.",
         yellowZoneInstructions: String = "Symptoms are present. Use your reliever inhaler. If not improving, contact your doctor.",
         redZoneInstructions: String = "Severe symptoms. Use your reliever inhaler immediately and seek emergency medical help.") {
        self.personalBestPeakFlow = personalBestPeakFlow
        self.greenZoneInstructions = greenZoneInstructions
        self.yellowZoneInstructions = yellowZoneInstructions
        self.redZoneInstructions = redZoneInstructions
    }
}
