//
//  AsthmaActionPlanView.swift
//  InhalerNag
//
//  Created by GitHub Copilot on 24/08/2025.
//

import SwiftUI

struct AsthmaActionPlanView: View {
    @Environment(\.presentationMode) var presentationMode
    @ObservedObject var viewModel: InhalerViewModel
    
    @State private var personalBest: String
    @State private var greenInstructions: String
    @State private var yellowInstructions: String
    @State private var redInstructions: String
    
    init(viewModel: InhalerViewModel) {
        self.viewModel = viewModel
        _personalBest = State(initialValue: "\(viewModel.actionPlan.personalBestPeakFlow)")
        _greenInstructions = State(initialValue: viewModel.actionPlan.greenZoneInstructions)
        _yellowInstructions = State(initialValue: viewModel.actionPlan.yellowZoneInstructions)
        _redInstructions = State(initialValue: viewModel.actionPlan.redZoneInstructions)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Target Peak Flow"), footer: Text("Set your target with guidance from your healthcare professional.")) {
                    TextField("Target Peak Flow (L/min)", text: $personalBest)
                        .keyboardType(.numberPad)
                }
                
                Section {
                    Text("The information in this app is for support only and is not a substitute for medical advice. Please speak to your healthcare professional for personalised guidance.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Section(header: Text("Green Zone (>80% of Personal Best)")) {
                    TextEditor(text: $greenInstructions)
                        .frame(height: 100)
                }
                
                Section(header: Text("Yellow Zone (50-80% of Personal Best)")) {
                    TextEditor(text: $yellowInstructions)
                        .frame(height: 100)
                }
                
                Section(header: Text("Red Zone (<50% of Personal Best)")) {
                    TextEditor(text: $redInstructions)
                        .frame(height: 100)
                }
            }
            .navigationTitle("Asthma Action Plan")
            .navigationBarItems(leading: Button("Cancel") {
                presentationMode.wrappedValue.dismiss()
            }, trailing: Button("Save") {
                savePlan()
                presentationMode.wrappedValue.dismiss()
            })
        }
    }
    
    private func savePlan() {
        guard let personalBestInt = Int(personalBest) else {
            // Handle error - maybe show an alert
            print("Invalid personal best value")
            return
        }
        
        let updatedPlan = AsthmaActionPlan(
            personalBestPeakFlow: personalBestInt,
            greenZoneInstructions: greenInstructions,
            yellowZoneInstructions: yellowInstructions,
            redZoneInstructions: redInstructions
        )
        
        viewModel.actionPlan = updatedPlan
    }
}

struct AsthmaActionPlanView_Previews: PreviewProvider {
    static var previews: some View {
        AsthmaActionPlanView(viewModel: InhalerViewModel())
    }
}
