import SwiftUI

struct SymptomHistoryView: View {
    @ObservedObject var viewModel: InhalerViewModel
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationView {
            List {
                ForEach(viewModel.symptomLogs) { log in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(log.date, style: .date)
                            .font(.headline)
                        
                        if !log.symptoms.isEmpty {
                            Text("Symptoms: \(log.symptoms.map { $0.rawValue }.joined(separator: ", "))")
                        }
                        
                        if !log.triggers.isEmpty {
                            Text("Triggers: \(log.triggers.map { $0.rawValue }.joined(separator: ", "))")
                        }
                        
                        if !log.notes.isEmpty {
                            Text("Notes: \(log.notes)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .navigationTitle("Symptom History")
            .navigationBarItems(trailing: Button("Done") { dismiss() })
        }
    }
}
