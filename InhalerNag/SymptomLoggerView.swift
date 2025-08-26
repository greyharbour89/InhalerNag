import SwiftUI

struct SymptomLoggerView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: InhalerViewModel

    @State private var selectedSymptoms = Set<Symptom>()
    @State private var selectedTriggers = Set<Trigger>()
    @State private var otherSymptomText = ""
    @State private var otherTriggerText = ""
    @State private var notes = ""
    @State private var date = Date()

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Symptoms")) {
                    MultiSelector(
                        label: Text("Select Symptoms"),
                        options: Symptom.allCases,
                        optionToString: { $0.rawValue },
                        selected: $selectedSymptoms
                    )
                    if selectedSymptoms.contains(.other) {
                        TextField("Other Symptom", text: $otherSymptomText)
                    }
                }

                Section(header: Text("Triggers")) {
                    MultiSelector(
                        label: Text("Select Triggers"),
                        options: Trigger.allCases,
                        optionToString: { $0.rawValue },
                        selected: $selectedTriggers
                    )
                    if selectedTriggers.contains(.other) {
                        TextField("Other Trigger", text: $otherTriggerText)
                    }
                }

                Section(header: Text("Date & Time")) {
                    DatePicker("Date", selection: $date)
                }

                Section(header: Text("Notes")) {
                    TextEditor(text: $notes)
                        .frame(height: 150)
                }
            }
            .navigationTitle("Log Symptoms")
            .navigationBarItems(
                leading: Button("Cancel") { dismiss() },
                trailing: Button("Save") { saveLog() }
            )
        }
    }

    private func saveLog() {
        var fullNotes = notes
        if selectedSymptoms.contains(.other), !otherSymptomText.isEmpty {
            fullNotes += "\nOther Symptom: \(otherSymptomText)"
        }
        if selectedTriggers.contains(.other), !otherTriggerText.isEmpty {
            fullNotes += "\nOther Trigger: \(otherTriggerText)"
        }

        let log = SymptomLog(
            date: date,
            symptoms: selectedSymptoms,
            triggers: selectedTriggers,
            notes: fullNotes.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        viewModel.addSymptomLog(log)
        dismiss()
    }
}

struct MultiSelector<LabelView: View, Selectable: Identifiable & Hashable>: View {
    let label: LabelView
    let options: [Selectable]
    let optionToString: (Selectable) -> String
    @Binding var selected: Set<Selectable>

    var body: some View {
        NavigationLink(destination: selectionView()) {
            HStack {
                label
                Spacer()
                Text(selected.isEmpty ? "None" : "\(selected.count) selected")
                    .foregroundColor(.gray)
            }
        }
    }

    private func selectionView() -> some View {
        List {
            ForEach(options) { option in
                Button(action: {
                    toggleSelection(option: option)
                }) {
                    HStack {
                        Text(optionToString(option))
                        Spacer()
                        if selected.contains(option) {
                            Image(systemName: "checkmark")
                        }
                    }
                }
                .foregroundColor(.primary)
            }
        }
        .listStyle(GroupedListStyle())
        .navigationTitle(Text("Select"))
    }

    private func toggleSelection(option: Selectable) {
        if selected.contains(option) {
            selected.remove(option)
        } else {
            selected.insert(option)
        }
    }
}
