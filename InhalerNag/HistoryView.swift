import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: InhalerViewModel
    let inhaler: InhalerSchedule
    @Environment(\.dismiss) var dismiss
    @Environment(\.dynamicTypeSize) var dynamicTypeSize
    @State private var showClearAllConfirmation = false

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.indigo.opacity(0.10), Color.mint.opacity(0.08)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                // Header
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 28 : 22))
                            .foregroundColor(.indigo)
                    }
                    .accessibilityLabel("Go back")
                    Spacer()
                    Text("History")
                        .font(.system(.largeTitle, weight: .bold))
                        .minimumScaleFactor(0.5)
                    Spacer()
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 16)
                
                VStack(spacing: 4) {
                    Text(inhaler.name)
                        .font(.system(.title2, weight: .bold))
                        .foregroundColor(.indigo)
                        .minimumScaleFactor(0.5)
                    Text("Dosage: \(inhaler.dosage)")
                        .font(.system(.subheadline))
                        .foregroundColor(.secondary)
                        .minimumScaleFactor(0.5)
                }

                if filteredHistory.isEmpty {
                    Spacer()
                    VStack(spacing: 18) {
                        Image(systemName: "tray")
                            .resizable()
                            .scaledToFit()
                            .frame(width: dynamicTypeSize.isAccessibilitySize ? 90 : 70, height: dynamicTypeSize.isAccessibilitySize ? 90 : 70)
                            .foregroundColor(.gray.opacity(0.35))
                        Text("No history yet for this inhaler.")
                            .font(.system(.title3))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.5)
                    }
                    .padding(.vertical, 30)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
                    Spacer()
                } else {
                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(filteredHistory) { entry in
                                HStack {
                                    ZStack {
                                        Circle()
                                            .fill(Color.mint.opacity(0.22))
                                            .frame(width: dynamicTypeSize.isAccessibilitySize ? 48 : 38, height: dynamicTypeSize.isAccessibilitySize ? 48 : 38)
                                        Image(systemName: "checkmark.seal.fill")
                                            .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 28 : 22))
                                            .foregroundColor(.mint)
                                    }
                                    VStack(alignment: .leading) {
                                        Text(dateLabel(entry.date))
                                            .font(.system(.headline))
                                            .minimumScaleFactor(0.5)
                                        Text("at \(timeLabel(entry.timeComponent))")
                                            .font(.system(.caption))
                                            .foregroundColor(.secondary)
                                            .minimumScaleFactor(0.5)
                                    }
                                    Spacer()
                                    Text("\(entry.puffs) puffs")
                                        .font(.system(.caption))
                                        .foregroundColor(.secondary)
                                        .minimumScaleFactor(0.5)
                                }
                                .padding(.horizontal)
                                .padding(.vertical, 8)
                                .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 16))
                            }
                        }
                        .padding(.vertical)
                    }
                    .padding([.leading, .trailing], 10)

                    Button(role: .destructive) {
                        showClearAllConfirmation = true
                    } label: {
                        Label("Clear All", systemImage: "trash")
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.10))
                            .foregroundColor(.red)
                            .cornerRadius(16)
                            .font(.system(.body, weight: .semibold))
                            .minimumScaleFactor(0.5)
                    }
                    .accessibilityLabel("Clear all history for \(inhaler.name)")
                    .padding(.top, 8)
                    .padding(.horizontal, 24)
                }
                Spacer(minLength: 10)
            }
            .padding(.bottom, 8)
        }
        .alert("Clear History", isPresented: $showClearAllConfirmation) {
            Button("Cancel", role: .cancel) { showClearAllConfirmation = false }
                .accessibilityLabel("Cancel clear history")
            Button("Clear", role: .destructive) {
                viewModel.clearHistory(for: inhaler)
            }
            .accessibilityLabel("Confirm clear history for \(inhaler.name)")
        } message: {
            Text("Are you sure you want to clear the history for '\(inhaler.name)'? This action cannot be undone.")
                .minimumScaleFactor(0.5)
        }
        .accessibilityLabel("Clear history confirmation alert")
    }

    var filteredHistory: [InhalerHistory] {
        viewModel.history
            .filter { $0.inhalerID == inhaler.id }
            .sorted { $0.date > $1.date }
    }

    func dateLabel(_ date: Date) -> String {
        return DateFormatter.mediumDateTime.string(from: date)
    }

    func timeLabel(_ comp: DateComponents) -> String {
        return comp.safeTimeString() ?? "Invalid Time"
    }
}
