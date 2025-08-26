//
//  CurrentZoneView.swift
//  InhalerNag
//
//  Created by GitHub Copilot on 24/08/2025.
//

import SwiftUI

struct CurrentZoneView: View {
    @ObservedObject var viewModel: InhalerViewModel

    var body: some View {
        if let zone = viewModel.currentAsthmaZone {
            VStack {
                Text("Current Zone: \(zone.rawValue)")
                    .font(.headline)
                    .foregroundColor(.white)
                Text(zoneMessage)
                    .font(.caption)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(zone.color)
            .cornerRadius(10)
            .padding(.horizontal)
        } else {
            // Optional: View to show when there's no peak flow data yet
            VStack {
                Text("Log a Peak Flow reading to see your current Asthma Zone.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding()
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.systemGray5))
            .cornerRadius(10)
            .padding(.horizontal)
        }
    }
    
    private var zoneMessage: String {
        guard let zone = viewModel.currentAsthmaZone else { return "" }
        switch zone {
        case .green:
            return viewModel.actionPlan.greenZoneInstructions
        case .yellow:
            return viewModel.actionPlan.yellowZoneInstructions
        case .red:
            return viewModel.actionPlan.redZoneInstructions
        }
    }
}

struct CurrentZoneView_Previews: PreviewProvider {
    static var previews: some View {
        let viewModel = InhalerViewModel()
        // Example: Manually set a peak flow to see a zone
        viewModel.actionPlan.personalBestPeakFlow = 500 // Ensure a valid plan
        viewModel.peakFlows.append(PeakFlow(value: 450, date: Date()))
        return CurrentZoneView(viewModel: viewModel)
    }
}
