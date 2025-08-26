import SwiftUI

struct SettingsView: View {
    @ObservedObject var viewModel: InhalerViewModel
    @Environment(\.dismiss) var dismiss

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
                        Image(systemName: "xmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(.indigo)
                    }
                    .accessibilityLabel("Dismiss settings")
                    Spacer()
                    Text("Settings")
                        .font(.largeTitle.bold())
                    Spacer()
                    Spacer() // for spacing symmetry
                }
                .padding(.horizontal)
                .padding(.top, 16)

                VStack(spacing: 18) {
                    Toggle("Sync with HealthKit", isOn: $viewModel.syncWithHealthKit)
                        .font(.headline)
                        .foregroundColor(.indigo)
                        .padding(.horizontal)
                    Text(viewModel.healthKitAuthorized ? "Connected to Health app" : "Not connected to Health app")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .padding(.horizontal)
                    if viewModel.syncWithHealthKit && !viewModel.healthKitAuthorized {
                        Button {
                            openSettings()
                        } label: {
                            Text("Go to Settings to Enable")
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.indigo.opacity(0.2))
                                .foregroundColor(.indigo)
                                .cornerRadius(16)
                                .font(.body.weight(.semibold))
                        }
                        .padding(.horizontal)
                        .accessibilityLabel("Go to app settings to enable HealthKit")
                    }
                }
                .padding(22)
                .background(.ultraThinMaterial)
                .cornerRadius(22)
                .shadow(color: Color.black.opacity(0.04), radius: 8, x: 0, y: 4)
                .padding(.horizontal)

                Spacer()
            }
            .padding(.bottom, 8)
        }
        .onChange(of: viewModel.syncWithHealthKit) { oldValue, newValue in
            viewModel.toggleHealthKitSync(newValue)
        }
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}

#Preview {
    SettingsView(viewModel: InhalerViewModel())
}
