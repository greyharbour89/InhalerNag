import SwiftUI
import Charts

struct PeakFlowHistoryView: View {
    @ObservedObject var viewModel: InhalerViewModel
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
                    Text("Peak Flow History")
                        .font(.system(.largeTitle, weight: .bold))
                    Spacer()
                    Spacer()
                }
                .padding(.horizontal)
                .padding(.top, 16)

                if viewModel.peakFlows.isEmpty {
                    Spacer()
                    VStack(spacing: 18) {
                        Image(systemName: "wind")
                            .resizable()
                            .scaledToFit()
                            .frame(width: dynamicTypeSize.isAccessibilitySize ? 90 : 70, height: dynamicTypeSize.isAccessibilitySize ? 90 : 70)
                            .foregroundColor(.gray.opacity(0.35))
                        Text("No peak flow readings yet.")
                            .font(.system(.title3))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, 30)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 22))
                    Spacer()
                } else {
                    // --- Add Chart ---
                    Chart(viewModel.peakFlows) { entry in
                        LineMark(
                            x: .value("Date", entry.date),
                            y: .value("Peak Flow", entry.value)
                        )
                        .foregroundStyle(Color.mint) // Style the line color

                        PointMark( // Optional: Add points for each reading
                            x: .value("Date", entry.date),
                            y: .value("Peak Flow", entry.value)
                        )
                        .foregroundStyle(Color.indigo)
                        .symbolSize(CGSize(width: 8, height: 8))
                    }
                    .chartYAxis {
                        AxisMarks(preset: .automatic, position: .leading) { value in
                            AxisGridLine()
                            AxisTick()
                            AxisValueLabel {
                                if let doubleValue = value.as(Double.self) {
                                    Text("\(doubleValue, specifier: "%.0f") L/min")
                                }
                            }
                        }
                    }
                    .chartXAxis {
                         AxisMarks(preset: .automatic) { value in
                             AxisGridLine()
                             AxisTick()
                             AxisValueLabel(format: .dateTime.month().day()) // Format date labels
                         }
                    }
                    .frame(height: 250) // Give the chart a fixed height
                    .padding()
                    .background(.thinMaterial)
                    .cornerRadius(16)
                    .padding(.horizontal, 10)
                    // --- End Chart ---

                    Text("Readings List") // Add a header for the list
                        .font(.headline)
                        .padding(.top)

                    ScrollView {
                        VStack(spacing: 12) {
                            ForEach(viewModel.peakFlows) { entry in
                                HStack {
                                    ZStack {
                                        Circle()
                                            .fill(Color.mint.opacity(0.22))
                                            .frame(width: dynamicTypeSize.isAccessibilitySize ? 48 : 38, height: dynamicTypeSize.isAccessibilitySize ? 48 : 38)
                                        Image(systemName: "wind")
                                            .font(.system(size: dynamicTypeSize.isAccessibilitySize ? 28 : 22))
                                            .foregroundColor(.mint)
                                    }
                                    VStack(alignment: .leading) {
                                        Text("\(entry.value, specifier: "%.0f") L/min")
                                            .font(.system(.headline))
                                        Text(dateLabel(entry.date))
                                            .font(.system(.caption))
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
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
                    }
                    .accessibilityLabel("Clear all peak flow readings")
                    .padding(.top, 8)
                    .padding(.horizontal, 24)
                }
                Spacer(minLength: 10)
            }
            .padding(.bottom, 8)
        }
        .alert("Clear History", isPresented: $showClearAllConfirmation) {
            Button("Cancel", role: .cancel) { showClearAllConfirmation = false }
                .accessibilityLabel("Cancel clear peak flow history")
            Button("Clear", role: .destructive) {
                viewModel.clearPeakFlows()
            }
            .accessibilityLabel("Confirm clear peak flow history")
        } message: {
            Text("Are you sure you want to clear all peak flow readings? This action cannot be undone.")
        }
        .accessibilityLabel("Clear peak flow history confirmation alert")
    }

    func dateLabel(_ date: Date) -> String {
        return DateFormatter.mediumDateTime.string(from: date)
    }
}

#Preview {
    PeakFlowHistoryView(viewModel: InhalerViewModel())
}
