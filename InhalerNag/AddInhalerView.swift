import SwiftUI

struct AddInhalerView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: InhalerViewModel
    var inhalerToEdit: InhalerSchedule?
    var editIndex: Int?

    @State private var name = ""
    @State private var dosage = ""
    @State private var times: [Date] = [Date()]
    @State private var showDuplicateAlert = false
    @State private var isAsRequired = false
    @State private var showDeleteConfirmation = false

    var body: some View {
        let gradientColors = [Color.indigo.opacity(0.11), Color.mint.opacity(0.14)]
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading, endPoint: .bottomTrailing
            ).ignoresSafeArea()
            VStack(spacing: 24) {
                headerView

                inputSection

                Spacer()

                actionButtons

                Spacer(minLength: 8)
            }
        }
        .onAppear {
            // Pre-fill fields if editing
            if let inhaler = inhalerToEdit {
                name = inhaler.name
                dosage = inhaler.dosage
                times = inhaler.times.compactMap { Calendar.current.date(from: $0) }
                if times.isEmpty { times = [Date()] }
                isAsRequired = inhaler.isAsRequired
            }
        }
        .alert("Duplicate Times", isPresented: $showDuplicateAlert) {
            Button("OK", role: .cancel) { showDuplicateAlert = false }
        } message: {
            Text("You have selected the same reminder time multiple times. Please choose unique times.")
        }
        .accessibilityLabel("Duplicate times alert")
        .alert("Delete Inhaler", isPresented: $showDeleteConfirmation) {
            Button("Cancel", role: .cancel) { showDeleteConfirmation = false }
                .accessibilityLabel("Cancel delete inhaler")
            Button("Delete", role: .destructive) {
                if let inhaler = inhalerToEdit {
                    viewModel.removeSchedule(inhaler)
                }
                dismiss()
            }
            .accessibilityLabel("Confirm delete inhaler \(name)")
        } message: {
            Text("Are you sure you want to delete '\(name)'? This action cannot be undone.")
        }
        .accessibilityLabel("Delete inhaler confirmation alert")
    }

    private var headerView: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2).foregroundColor(.indigo)
            }
            .accessibilityLabel("Dismiss")
            Spacer()
            Text(inhalerToEdit == nil ? "Add Inhaler" : "Edit Inhaler")
                .font(.largeTitle.bold())
            Spacer()
            Spacer()
        }
        .padding(.top, 16).padding(.horizontal)
    }

    private var inputSection: some View {
        VStack(spacing: 18) {
            TextField("Name (e.g. Albuterol)", text: $name)
                .padding().background(.thinMaterial).cornerRadius(12)
                .autocapitalization(.words)
                .onSubmit {
                    name = name.trimmingCharacters(in: .whitespacesAndNewlines)
                }
            TextField("Dosage (e.g. 2 puffs)", text: $dosage)
                .padding().background(.thinMaterial).cornerRadius(12)
                .onSubmit {
                    dosage = dosage.trimmingCharacters(in: .whitespacesAndNewlines)
                }
            Toggle("As-Required Inhaler", isOn: $isAsRequired)
                .font(.headline).foregroundColor(.indigo)
            if !isAsRequired {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Reminder Times")
                        .font(.headline).foregroundColor(.secondary)
                    ForEach(times.indices, id: \.self) { idx in
                        HStack {
                            DatePicker("", selection: $times[idx], displayedComponents: .hourAndMinute)
                                .labelsHidden()
                            if times.count > 1 {
                                Button(role: .destructive) {
                                    times.remove(at: idx)
                                } label: {
                                    Image(systemName: "minus.circle.fill").foregroundColor(.red)
                                }
                                .accessibilityLabel("Remove time at index \(idx + 1)")
                            }
                        }
                    }
                    Button {
                        times.append(Date())
                    } label: {
                        Label("Add Time", systemImage: "plus.circle.fill")
                            .foregroundColor(.indigo)
                    }
                    .disabled(times.count >= InhalerConstants.maxReminderTimes)
                    .accessibilityLabel("Add another reminder time")
                }
            }
        }
        .padding(22)
        .background(.ultraThinMaterial).cornerRadius(22)
        .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
        .padding(.horizontal)
    }

    private var actionButtons: some View {
        VStack(spacing: 0) {
            Button(action: saveInhaler) {
                Text(inhalerToEdit == nil ? "Save Inhaler" : "Save Changes")
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background((!name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !dosage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty) ? Color.indigo : Color.gray.opacity(0.3))
                    .foregroundColor(.white)
                    .cornerRadius(16)
                    .font(.headline)
            }
            .padding()
            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || dosage.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .accessibilityLabel(inhalerToEdit == nil ? "Save new inhaler" : "Save changes to inhaler")
            if inhalerToEdit != nil {
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Label("Delete Inhaler", systemImage: "trash")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red.opacity(0.11))
                        .foregroundColor(.red)
                        .cornerRadius(16)
                        .font(.body.weight(.semibold))
                }
                .padding(.horizontal, 12)
                .accessibilityLabel("Delete inhaler \(name)")
            }
        }
    }

    private func saveInhaler() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedDosage = dosage.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty, !trimmedDosage.isEmpty else {
            // This should not happen due to the button's disabled state, but it's a good safeguard.
            return
        }

        let comps = isAsRequired ? [] : times.map { Calendar.current.dateComponents([.hour, .minute], from: $0) }
        if !isAsRequired {
            let timeStrings = comps.compactMap { $0.safeTimeString() }
            if Set(timeStrings).count != timeStrings.count {
                showDuplicateAlert = true
                return
            }
        }

        let schedule = InhalerSchedule(name: trimmedName, dosage: trimmedDosage, times: comps, isAsRequired: isAsRequired)
        if let editIdx = editIndex, let old = inhalerToEdit {
            viewModel.editSchedule(at: editIdx, newSchedule: schedule, oldSchedule: old)
        } else {
            viewModel.addSchedule(schedule)
        }
        dismiss()
    }
}

