import SwiftUI

struct TakeInhalerView: View {
    @ObservedObject var viewModel: InhalerViewModel
    let inhaler: InhalerSchedule
    @State private var showConfirm = false
    @State private var chosenTime: DateComponents?
    @State private var showHistory = false
    @State private var showHealthKitAlert = false

    var body: some View {
        VStack {
            VStack(spacing: 16) {
                Text(inhaler.name)
                    .font(.largeTitle.bold())
                Text("Dosage: \(inhaler.dosage)")
                    .font(.headline)
            }
            .padding(.top, 32)

            if inhaler.isAsRequired {
                VStack(spacing: 16) {
                    Text("As-Required Inhaler")
                        .font(.title3)
                        .padding(.top, 32)
                    Button {
                        chosenTime = Calendar.current.dateComponents([.hour, .minute], from: Date())
                        showConfirm = true
                    } label: {
                        Text("Log Dose Now")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.indigo)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                            .font(.headline)
                    }
                    .padding(.horizontal)
                    .accessibilityLabel("Log dose for \(inhaler.name)")
                }
            } else {
                Text("Scheduled Times")
                    .font(.title3)
                    .padding(.top, 32)

                List {
                    ForEach(inhaler.times, id: \.self) { time in
                        HStack {
                            Text(timeString(time))
                                .font(.body)
                            Spacer()
                            if viewModel.takenToday(for: inhaler, at: time) {
                                Image(systemName: "checkmark.seal.fill")
                                    .foregroundColor(.mint)
                            } else {
                                Button {
                                    chosenTime = time
                                    showConfirm = true
                                } label: {
                                    Text("Mark as taken")
                                }
                                .buttonStyle(.borderedProminent)
                                .accessibilityLabel("Mark dose as taken for \(inhaler.name) at \(timeString(time))")
                            }
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }

            Spacer()

            Button {
                showHistory = true
            } label: {
                HStack {
                    Image(systemName: "clock.arrow.circlepath")
                    Text("View History")
                }
            }
            .padding(.bottom, 16)
            .accessibilityLabel("View history for \(inhaler.name)")
        }
        .navigationTitle("Confirm Dose")
        .sheet(isPresented: $showHistory) {
            HistoryView(viewModel: viewModel, inhaler: inhaler)
        }
        .alert("Confirm", isPresented: $showConfirm) {
            Button("Cancel", role: .cancel) { showConfirm = false }
                .accessibilityLabel("Cancel dose confirmation")
            Button("Yes, taken!", role: .destructive) {
                if let chosenTime = chosenTime {
                    let puffs = parsePuffs(from: inhaler.dosage)
                    let history = InhalerHistory(inhalerID: inhaler.id, timeComponent: chosenTime, date: Date(), puffs: puffs)
                    viewModel.addHistory(history)
                    showHealthKitAlert = viewModel.syncWithHealthKit && !viewModel.healthKitAuthorized
                }
                showConfirm = false
            }
            .accessibilityLabel("Confirm dose taken for \(inhaler.name)")
        } message: {
            Text("Did you actually take '\(inhaler.name)' for the \(inhaler.isAsRequired ? "current dose" : "scheduled time \(chosenTime.map { timeString($0) } ?? "")")?")
        }
        .accessibilityLabel("Confirm dose alert")
        .alert("HealthKit Sync Disabled", isPresented: $showHealthKitAlert) {
            Button("OK", role: .cancel) { showHealthKitAlert = false }
                .accessibilityLabel("Dismiss HealthKit sync alert")
            Button("Go to Settings") { showSettings() }
                .accessibilityLabel("Go to settings to enable HealthKit sync")
        } message: {
            Text("HealthKit access is not authorized. Enable it in Settings to sync doses with the Health app.")
        }
        .accessibilityLabel("HealthKit sync disabled alert")
    }

    func timeString(_ comp: DateComponents) -> String {
        return comp.safeTimeString() ?? "Invalid Time"
    }

    func parsePuffs(from dosage: String) -> Int {
        // Look for the first number in the dosage string
        let numberRegex = try? NSRegularExpression(pattern: #"\d+"#)
        let range = NSRange(location: 0, length: dosage.utf16.count)
        
        if let match = numberRegex?.firstMatch(in: dosage, range: range) {
            let matchRange = Range(match.range, in: dosage)
            if let matchRange = matchRange {
                let numberString = String(dosage[matchRange])
                return Int(numberString) ?? 1
            }
        }
        
        return 1 // Default fallback
    }

    private func showSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
