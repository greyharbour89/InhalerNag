import Foundation
import HealthKit

class InhalerViewModel: ObservableObject {
    @Published var schedules: [InhalerSchedule] = []
    @Published var history: [InhalerHistory] = []
    @Published var peakFlows: [PeakFlow] = []
    @Published var symptomLogs: [SymptomLog] = []
    @Published var actionPlan: AsthmaActionPlan = AsthmaActionPlan()
    @Published var healthKitAuthorized: Bool = false
    @Published var syncWithHealthKit: Bool = false
    private let healthStore: HKHealthStore?

    private let schedulesKey = InhalerConstants.schedulesKey
    private let historyKey = InhalerConstants.historyKey
    private let peakFlowKey = InhalerConstants.peakFlowKey
    private let symptomLogKey = "SymptomLogs"
    private let actionPlanKey = "AsthmaActionPlan"
    private let syncWithHealthKitKey = InhalerConstants.syncWithHealthKitKey

    init() {
        if HKHealthStore.isHealthDataAvailable() {
            healthStore = HKHealthStore()
            print("HealthKit is available on this device")
            syncWithHealthKit = UserDefaults.standard.bool(forKey: syncWithHealthKitKey)
            if syncWithHealthKit {
                requestHealthKitAuthorization()
            }
        } else {
            healthStore = nil
            healthKitAuthorized = false
            print("HealthKit is not available on this device")
        }
        loadSchedules()
        loadHistory()
        loadPeakFlows()
        loadSymptomLogs()
        loadActionPlan()
    }

    var currentAsthmaZone: AsthmaZone? {
        guard let latestPeakFlow = peakFlows.first else {
            return nil
        }
        
        let personalBest = Double(actionPlan.personalBestPeakFlow)
        guard personalBest > 0 else { return nil }
        
        let percentage = (latestPeakFlow.value / personalBest) * 100
        
        if percentage >= 80 {
            return .green
        } else if percentage >= 50 {
            return .yellow
        } else {
            return .red
        }
    }

    func requestHealthKitAuthorization() {
        guard let healthStore = healthStore else {
            print("HealthKit authorization skipped: healthStore is nil")
            healthKitAuthorized = false
            return
        }

        guard let inhalerType = HKObjectType.quantityType(forIdentifier: .inhalerUsage),
              let peakFlowType = HKObjectType.quantityType(forIdentifier: .peakExpiratoryFlowRate) else {
            print("HealthKit authorization skipped: types not supported")
            healthKitAuthorized = false
            return
        }

        let typesToWrite: Set = [inhalerType, peakFlowType]
        let typesToRead: Set = [inhalerType, peakFlowType]

        print("Requesting HealthKit authorization for read/write inhalerUsage and peakFlow")
        healthStore.requestAuthorization(toShare: typesToWrite, read: typesToRead) { success, error in
            DispatchQueue.main.async {
                if let error = error {
                    print("HealthKit authorization failed: \(error)")
                    self.healthKitAuthorized = false
                } else {
                    self.healthKitAuthorized = success
                    print("HealthKit authorization \(success ? "granted" : "denied")")
                    let writeStatus = healthStore.authorizationStatus(for: inhalerType)
                    print("Current write authorization status: \(writeStatus.rawValue)")
                }
            }
        }
    }

    private func saveInhalerUsageToHealthKit(puffs: Int, date: Date) {
        guard syncWithHealthKit,
              healthKitAuthorized,
              let healthStore = healthStore,
              let inhalerType = HKQuantityType.quantityType(forIdentifier: .inhalerUsage) else {
            print("Skipping HealthKit save: sync=\(syncWithHealthKit), authorized=\(healthKitAuthorized), healthStore=\(healthStore != nil)")
            return
        }

        print("Saving to HealthKit: \(puffs) puffs at \(date)")
        let quantity = HKQuantity(unit: HKUnit.count(), doubleValue: Double(puffs))
        let sample = HKQuantitySample(type: inhalerType, quantity: quantity, start: date, end: date)

        healthStore.save(sample) { success, error in
            if let error = error {
                ErrorLogger.shared.log(error, context: "saveInhalerUsageToHealthKit")
            } else if success {
                ErrorLogger.shared.logInfo("Saved \(puffs) puffs to HealthKit at \(date)", context: "HealthKit")
            }
        }
    }

    private func savePeakFlowToHealthKit(value: Double, date: Date) {
        guard syncWithHealthKit,
              healthKitAuthorized,
              let healthStore = healthStore,
              let peakFlowType = HKQuantityType.quantityType(forIdentifier: .peakExpiratoryFlowRate) else {
            print("Skipping HealthKit save: sync=\(syncWithHealthKit), authorized=\(healthKitAuthorized), healthStore=\(healthStore != nil)")
            return
        }

        print("Saving to HealthKit: \(value) L/min at \(date)")
        let quantity = HKQuantity(unit: HKUnit.liter().unitDivided(by: HKUnit.minute()), doubleValue: value)
        let sample = HKQuantitySample(type: peakFlowType, quantity: quantity, start: date, end: date)

        healthStore.save(sample) { success, error in
            if let error = error {
                ErrorLogger.shared.log(error, context: "savePeakFlowToHealthKit")
            } else if success {
                ErrorLogger.shared.logInfo("Saved \(value) L/min to HealthKit at \(date)", context: "HealthKit")
            }
        }
    }

    func toggleHealthKitSync(_ enabled: Bool) {
        print("Toggling HealthKit sync to: \(enabled)")
        syncWithHealthKit = enabled
        UserDefaults.standard.set(enabled, forKey: syncWithHealthKitKey)
        if enabled && !healthKitAuthorized {
            print("HealthKit not authorized yet, requesting authorization")
            requestHealthKitAuthorization()
        }
        // Don't reset healthKitAuthorized when disabling sync - keep the authorization state
        print("HealthKit sync \(enabled ? "enabled" : "disabled")")
    }

    func addSchedule(_ schedule: InhalerSchedule) {
        schedules.append(schedule)
        saveSchedules()
        if !schedule.isAsRequired {
            NotificationManager.shared.scheduleInhalerReminders(for: schedule)
        }
    }

    func editSchedule(at idx: Int, newSchedule: InhalerSchedule, oldSchedule: InhalerSchedule) {
        guard idx >= 0 && idx < schedules.count else {
            ErrorLogger.shared.log(InhalerError.invalidInput("Invalid schedule index: \(idx)"), context: "editSchedule")
            return
        }
        
        NotificationManager.shared.removeInhalerReminders(for: oldSchedule)
        schedules[idx] = newSchedule
        saveSchedules()
        if !newSchedule.isAsRequired {
            NotificationManager.shared.scheduleInhalerReminders(for: newSchedule)
        }
    }

    func removeSchedule(_ schedule: InhalerSchedule) {
        schedules.removeAll { $0.id == schedule.id }
        history.removeAll { $0.inhalerID == schedule.id }
        saveSchedules()
        saveHistory()
        NotificationManager.shared.removeInhalerReminders(for: schedule)
    }

    func saveSchedules() {
        do {
            let encoded = try JSONEncoder().encode(schedules)
            UserDefaults.standard.set(encoded, forKey: schedulesKey)
        } catch {
            ErrorLogger.shared.log(error, context: "saveSchedules")
        }
    }

    func loadSchedules() {
        guard let data = UserDefaults.standard.data(forKey: schedulesKey) else {
            schedules = []
            return
        }
        
        do {
            let decoded = try JSONDecoder().decode([InhalerSchedule].self, from: data)
            schedules = decoded
        } catch {
            ErrorLogger.shared.log(error, context: "loadSchedules")
            schedules = []
        }
    }

    func saveHistory() {
        do {
            let encoded = try JSONEncoder().encode(history)
            UserDefaults.standard.set(encoded, forKey: historyKey)
        } catch {
            ErrorLogger.shared.log(error, context: "saveHistory")
        }
    }

    func loadHistory() {
        guard let data = UserDefaults.standard.data(forKey: historyKey) else {
            history = []
            return
        }
        
        do {
            let decoded = try JSONDecoder().decode([InhalerHistory].self, from: data)
            history = decoded
        } catch {
            ErrorLogger.shared.log(error, context: "loadHistory")
            history = []
        }
    }

    func addHistory(_ entry: InhalerHistory) {
        history.insert(entry, at: 0)
        saveHistory()
        saveInhalerUsageToHealthKit(puffs: entry.puffs, date: entry.date)
    }

    func clearHistory(for schedule: InhalerSchedule) {
        history.removeAll { $0.inhalerID == schedule.id }
        saveHistory()
    }

    func takenToday(for inhaler: InhalerSchedule, at time: DateComponents) -> Bool {
        let now = Date()
        guard let targetHour = time.hour, let targetMinute = time.minute else {
            return false
        }
        
        return history.contains(where: {
            guard let historyHour = $0.timeComponent.hour,
                  let historyMinute = $0.timeComponent.minute else {
                return false
            }
            
            return $0.inhalerID == inhaler.id &&
                   historyHour == targetHour &&
                   historyMinute == targetMinute &&
                   Calendar.current.isDate($0.date, inSameDayAs: now)
        })
    }

    func addPeakFlow(_ peakFlow: PeakFlow) {
        peakFlows.insert(peakFlow, at: 0)
        savePeakFlows()
        savePeakFlowToHealthKit(value: peakFlow.value, date: peakFlow.date)
    }

    func savePeakFlows() {
        do {
            let encoded = try JSONEncoder().encode(peakFlows)
            UserDefaults.standard.set(encoded, forKey: peakFlowKey)
        } catch {
            ErrorLogger.shared.log(error, context: "savePeakFlows")
        }
    }

    func loadPeakFlows() {
        guard let data = UserDefaults.standard.data(forKey: peakFlowKey) else {
            peakFlows = []
            return
        }
        
        do {
            let decoded = try JSONDecoder().decode([PeakFlow].self, from: data)
            peakFlows = decoded
        } catch {
            ErrorLogger.shared.log(error, context: "loadPeakFlows")
            peakFlows = []
        }
    }

    func clearPeakFlows() {
        peakFlows.removeAll()
        savePeakFlows()
    }
    
    // MARK: - Symptom Logging
    
    func addSymptomLog(_ log: SymptomLog) {
        symptomLogs.insert(log, at: 0)
        saveSymptomLogs()
    }
    
    func saveSymptomLogs() {
        do {
            let encoded = try JSONEncoder().encode(symptomLogs)
            UserDefaults.standard.set(encoded, forKey: symptomLogKey)
        } catch {
            ErrorLogger.shared.log(error, context: "saveSymptomLogs")
        }
    }
    
    func loadSymptomLogs() {
        guard let data = UserDefaults.standard.data(forKey: symptomLogKey) else {
            symptomLogs = []
            return
        }
        
        do {
            let decoded = try JSONDecoder().decode([SymptomLog].self, from: data)
            symptomLogs = decoded
        } catch {
            ErrorLogger.shared.log(error, context: "loadSymptomLogs")
            symptomLogs = []
        }
    }
    
    func clearSymptomLogs() {
        symptomLogs.removeAll()
        saveSymptomLogs()
    }
    
    // MARK: - Asthma Action Plan
    
    func saveActionPlan() {
        do {
            let encoded = try JSONEncoder().encode(actionPlan)
            UserDefaults.standard.set(encoded, forKey: actionPlanKey)
            // Manually trigger an update for views observing the view model
            DispatchQueue.main.async {
                self.objectWillChange.send()
            }
        } catch {
            ErrorLogger.shared.log(error, context: "saveActionPlan")
        }
    }
    
    func loadActionPlan() {
        guard let data = UserDefaults.standard.data(forKey: actionPlanKey) else {
            self.actionPlan = AsthmaActionPlan()
            return
        }
        
        do {
            let decoded = try JSONDecoder().decode(AsthmaActionPlan.self, from: data)
            self.actionPlan = decoded
        } catch {
            ErrorLogger.shared.log(error, context: "loadActionPlan")
            self.actionPlan = AsthmaActionPlan()
        }
    }
}
