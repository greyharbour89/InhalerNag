import SwiftUI

// Wrapper to make selectedEdit Identifiable for .sheet(item:)
struct EditInhaler: Identifiable {
    let id: UUID
    let inhaler: InhalerSchedule
    let index: Int
}

struct ContentView: View {
    @StateObject var viewModel = InhalerViewModel()
    @State private var showAdd = false
    @State private var selectedEdit: EditInhaler?
    @State private var showSettings = false
    @State private var showPeakFlowInput = false
    @State private var showPeakFlowHistory = false
    @State private var showSymptomLogger = false
    @State private var showSymptomHistory = false
    @State private var showActionPlan = false

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.indigo.opacity(0.09),
                        Color.mint.opacity(0.11)
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing)
                .ignoresSafeArea()

                VStack {
                    CurrentZoneView(viewModel: viewModel)
                        .padding(.top)

                    HStack {
                        Text("Your Inhalers")
                            .font(.system(size: 34, weight: .bold))
                        Spacer()
                        Button(action: { showSettings = true }) {
                            Image(systemName: "gearshape.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.indigo)
                        }
                        .accessibilityLabel("Open settings")
                        Button(action: { showAdd = true }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 26))
                                .foregroundColor(.indigo)
                        }
                        .accessibilityLabel("Add a new inhaler")
                    }
                    .padding(.top, 32)
                    .padding(.horizontal, 24)

                    HStack {
                        Menu {
                            Button(action: { showPeakFlowInput = true }) {
                                Label("Add Peak Flow", systemImage: "wind")
                            }
                            Button(action: { showPeakFlowHistory = true }) {
                                Label("Peak Flow History", systemImage: "clock.arrow.circlepath")
                            }
                            Button(action: { showSymptomLogger = true }) {
                                Label("Log Symptoms", systemImage: "pencil.and.scribble")
                            }
                            Button(action: { showSymptomHistory = true }) {
                                Label("Symptom History", systemImage: "list.bullet.clipboard")
                            }
                            Divider()
                            Button(action: { showActionPlan = true }) {
                                Label("Asthma Action Plan", systemImage: "doc.text.magnifyingglass")
                            }
                        } label: {
                            Label("More", systemImage: "ellipsis.circle.fill")
                                .font(.system(.body, weight: .semibold))
                                .padding(.vertical, 10)
                                .padding(.horizontal, 16)
                                .background(Color.indigo.opacity(0.1))
                                .foregroundColor(.indigo)
                                .cornerRadius(12)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 8)

                    Spacer(minLength: 20)

                    if viewModel.schedules.isEmpty {
                        VStack(spacing: 22) {
                            Image(systemName: "lungs.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 60, height: 60)
                                .foregroundColor(.indigo.opacity(0.36))
                            Text("No inhalers set up yet.")
                                .font(.title2.weight(.semibold))
                                .foregroundColor(.secondary)
                            Button(action: { showAdd = true }) {
                                Text("Add Inhaler")
                                    .fontWeight(.semibold)
                                    .padding(.vertical, 14)
                                    .frame(maxWidth: .infinity)
                                    .background(Color.indigo)
                                    .foregroundColor(.white)
                                    .cornerRadius(14)
                            }
                            .padding(.horizontal, 16)
                            .accessibilityLabel("Add your first inhaler")
                        }
                        .padding(26)
                        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
                        .padding(.horizontal, 30)
                        .shadow(color: Color.black.opacity(0.04), radius: 10, y: 6)
                        .padding(.top, 32)
                    } else {
                        ScrollView {
                            VStack(spacing: 18) {
                                ForEach(Array(viewModel.schedules.enumerated()), id: \.element.id) { index, inhaler in
                                    HStack(spacing: 0) {
                                        NavigationLink(destination: TakeInhalerView(viewModel: viewModel, inhaler: inhaler)) {
                                            HStack(spacing: 16) {
                                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                                    .fill(Color.indigo.opacity(0.13))
                                                    .frame(width: 54, height: 54)
                                                    .overlay(
                                                        Image(systemName: "lungs.fill")
                                                            .font(.system(size: 28, weight: .bold))
                                                            .foregroundColor(.indigo)
                                                    )
                                                VStack(alignment: .leading, spacing: 4) {
                                                    Text(inhaler.name)
                                                        .font(.headline)
                                                        .foregroundColor(.primary)
                                                    Text("Dosage: \(inhaler.dosage)")
                                                        .font(.subheadline)
                                                        .foregroundColor(.secondary)
                                                    if !inhaler.isAsRequired {
                                                        let validTimes = inhaler.times.compactMap { $0.safeTimeString() }
                                                        Text("Times: \(validTimes.joined(separator: ", "))")
                                                            .font(.caption)
                                                            .foregroundColor(.secondary)
                                                    } else {
                                                        Text("As-Required")
                                                            .font(.caption)
                                                            .foregroundColor(.secondary)
                                                    }
                                                }
                                                Spacer()
                                            }
                                            .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)
                                        
                                        Button {
                                            selectedEdit = EditInhaler(id: inhaler.id, inhaler: inhaler, index: index)
                                        } label: {
                                            Image(systemName: "pencil.circle.fill")
                                                .font(.system(size: 20))
                                                .foregroundColor(.indigo)
                                                .background(Color.white)
                                                .clipShape(Circle())
                                                .shadow(color: .black.opacity(0.1), radius: 2, x: 0, y: 1)
                                        }
                                        .buttonStyle(.plain)
                                        .padding(.trailing, 2)
                                        .accessibilityLabel("Edit inhaler \(inhaler.name)")
                                        
                                        Image(systemName: "chevron.right")
                                            .foregroundColor(.gray)
                                            .padding(.trailing, 8)
                                    }
                                    .padding(14)
                                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .shadow(color: Color.indigo.opacity(0.03), radius: 3, y: 2)
                                    .padding(.horizontal, 5)
                                }
                            }
                            .padding(.top, 12)
                        }
                    }
                    Spacer()
                }
                .sheet(isPresented: $showAdd) {
                    AddInhalerView(viewModel: viewModel)
                }
                .sheet(item: $selectedEdit) { edit in
                    AddInhalerView(viewModel: viewModel, inhalerToEdit: edit.inhaler, editIndex: edit.index)
                }
                .sheet(isPresented: $showSettings) {
                    SettingsView(viewModel: viewModel)
                }
                .sheet(isPresented: $showPeakFlowInput) {
                    PeakFlowInputView(viewModel: viewModel)
                }
                .sheet(isPresented: $showPeakFlowHistory) {
                    PeakFlowHistoryView(viewModel: viewModel)
                }
                .sheet(isPresented: $showSymptomLogger) {
                    SymptomLoggerView(viewModel: viewModel)
                }
                .sheet(isPresented: $showSymptomHistory) {
                    SymptomHistoryView(viewModel: viewModel)
                }
                .sheet(isPresented: $showActionPlan) {
                    AsthmaActionPlanView(viewModel: viewModel)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
        }
        .onAppear {
            NotificationManager.shared.requestAuthorization()
            UNUserNotificationCenter.current().delegate = NotificationManager.shared
        }
    }
}

#Preview {
    ContentView()
}
