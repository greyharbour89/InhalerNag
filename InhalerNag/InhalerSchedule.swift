import Foundation

struct InhalerSchedule: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var dosage: String
    var times: [DateComponents] // hour and minute
    var isAsRequired: Bool // true for as-required inhalers

    init(name: String, dosage: String, times: [DateComponents], isAsRequired: Bool = false) {
        self.id = UUID()
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.dosage = dosage.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate and filter valid time components
        self.times = times.compactMap { component in
            guard let hour = component.hour, let minute = component.minute,
                  hour >= 0, hour <= 23, minute >= 0, minute <= 59 else {
                return nil
            }
            return component
        }
        
        self.isAsRequired = isAsRequired
    }
}
