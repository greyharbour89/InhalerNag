import SwiftUI

struct OnboardingView: View {
    @Binding var showOnboarding: Bool

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [Color.indigo.opacity(0.10), Color.mint.opacity(0.08)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Welcome to InhaleEase!")
                    .font(.largeTitle.bold())
                    .foregroundColor(.indigo)
                    .padding(.top, 32)

                VStack(spacing: 18) {
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: "lungs.fill")
                            .font(.title)
                            .foregroundColor(.indigo)
                            .frame(width: 30, alignment: .center)
                        Text("Track your inhaler usage easily.")
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: "bell.fill")
                            .font(.title)
                            .foregroundColor(.indigo)
                            .frame(width: 30, alignment: .center)
                        Text("Set reminders for scheduled doses.")
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                    HStack(alignment: .center, spacing: 12) {
                        Image(systemName: "heart.fill")
                            .font(.title)
                            .foregroundColor(.indigo)
                            .frame(width: 30, alignment: .center)
                        Text("Sync with HealthKit to share data.")
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                        HStack(alignment: .center, spacing: 12) {
                            Image(systemName: "cross.case.fill")
                                .font(.title)
                                .foregroundColor(.indigo)
                                .frame(width: 30, alignment: .center)
                            Text("Create your Asthma Action Plan.")
                                .font(.headline)
                                .foregroundColor(.primary)
                        }
                        HStack(alignment: .center, spacing: 12) {
                            Image(systemName: "waveform.path.ecg")
                                .font(.title)
                                .foregroundColor(.indigo)
                                .frame(width: 30, alignment: .center)
                            Text("Log symptoms and triggers to spot patterns.")
                                .font(.headline)
                                .foregroundColor(.primary)
                        }
                        HStack(alignment: .center, spacing: 12) {
                            Image(systemName: "ellipsis.circle.fill")
                                .font(.title)
                                .foregroundColor(.indigo)
                                .frame(width: 30, alignment: .center)
                            Text("Access all features from the new streamlined menu.")
                                .font(.headline)
                                .foregroundColor(.primary)
                        }
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(22)
                .padding(.horizontal)

                Spacer()

                Button {
                    showOnboarding = false
                    UserDefaults.standard.set(true, forKey: InhalerConstants.hasSeenOnboardingKey)
                } label: {
                    Text("Get Started")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.indigo)
                        .foregroundColor(.white)
                        .cornerRadius(16)
                        .font(.headline)
                }
                .padding()
                .accessibilityLabel("Start using the app")
            }
        }
    }
}

#Preview {
    OnboardingView(showOnboarding: .constant(true))
}
