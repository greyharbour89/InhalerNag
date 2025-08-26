import Foundation

enum Symptom: String, CaseIterable, Codable, Identifiable, Hashable {
    case wheeze = "Wheeze"
    case cough = "Cough"
    case chestTightness = "Chest Tightness"
    case shortnessOfBreath = "Shortness of Breath"
    case nightSymptoms = "Night Symptoms"
    case other = "Other"

    var id: String { self.rawValue }
}

enum Trigger: String, CaseIterable, Codable, Identifiable, Hashable {
    case pollen = "Pollen"
    case exercise = "Exercise"
    case coldAir = "Cold Air"
    case illness = "Illness"
    case dust = "Dust"
    case pets = "Pets"
    case smoke = "Smoke"
    case strongEmotions = "Strong Emotions"
    case other = "Other"

    var id: String { self.rawValue }
}

struct SymptomLog: Identifiable, Codable, Hashable {
    var id = UUID()
    var date: Date
    var symptoms: Set<Symptom>
    var triggers: Set<Trigger>
    var notes: String
}
