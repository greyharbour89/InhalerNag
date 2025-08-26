import SwiftUI

struct PeakFlowInputView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var viewModel: InhalerViewModel
    @State private var value: String = ""
    @State private var date: Date = Date()
    @State private var showInvalidInputAlert = false
    
    private var isValidInput: Bool {
        guard !value.isEmpty,
              let doubleValue = Double(value),
              doubleValue >= InhalerConstants.minPeakFlowValue,
              doubleValue <= InhalerConstants.maxPeakFlowValue else {
            return false
        }
        return true
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.indigo.opacity(0.11), Color.mint.opacity(0.14)]),
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.indigo)
                    }
                    .accessibilityLabel("Dismiss")
                    Spacer()
                    Text("Add Peak Flow")
                        .font(.largeTitle.bold())
                    Spacer()
                    Spacer()
                }
                .padding(.top, 16)
                .padding(.horizontal)

                VStack(spacing: 18) {
                    TextField("Peak Flow (L/min)", text: $value)
                        .keyboardType(.decimalPad)
                        .padding()
                        .background(.thinMaterial)
                        .cornerRadius(12)
                        .onChange(of: value) { _, newValue in
                            // Filter to allow only numbers and one decimal point
                            let filtered = newValue.filter { $0.isNumber || $0 == "." }
                            let decimalCount = filtered.filter { $0 == "." }.count
                            if decimalCount <= 1 {
                                value = filtered
                            } else {
                                // Remove extra decimal points
                                let components = filtered.components(separatedBy: ".")
                                if components.count > 2 {
                                    value = components[0] + "." + components[1]
                                }
                            }
                        }
                    DatePicker("Date and Time", selection: $date, displayedComponents: [.date, .hourAndMinute])
                        .labelsHidden()
                        .padding()
                        .background(.thinMaterial)
                        .cornerRadius(12)
                }
                .padding(22)
                .background(.ultraThinMaterial)
                .cornerRadius(22)
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
                .padding(.horizontal)

                Spacer()

                Button {
                    guard let peakFlowValue = Double(value), 
                          peakFlowValue >= InhalerConstants.minPeakFlowValue, 
                          peakFlowValue <= InhalerConstants.maxPeakFlowValue else {
                        showInvalidInputAlert = true
                        return
                    }
                    let peakFlow = PeakFlow(value: peakFlowValue, date: date)
                    viewModel.addPeakFlow(peakFlow)
                    dismiss()
                } label: {
                    Text("Save Reading")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(isValidInput ? Color.indigo : Color.gray.opacity(0.3))
                        .foregroundColor(.white)
                        .cornerRadius(16)
                        .font(.headline)
                }
                .padding()
                .disabled(!isValidInput)
                .accessibilityLabel("Save peak flow reading")

                Spacer(minLength: 8)
            }
        }
        .alert("Invalid Input", isPresented: $showInvalidInputAlert) {
            Button("OK", role: .cancel) { showInvalidInputAlert = false }
        } message: {
            Text("Please enter a valid peak flow value between \(Int(InhalerConstants.minPeakFlowValue))-\(Int(InhalerConstants.maxPeakFlowValue)) L/min.")
        }
        .accessibilityLabel("Invalid peak flow input alert")
    }
}

#Preview {
    PeakFlowInputView(viewModel: InhalerViewModel())
}
