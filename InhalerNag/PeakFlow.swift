import Foundation

struct PeakFlow: Identifiable, Codable {
    var id: UUID = UUID()
    let value: Double // L/min
    let date: Date // date and time of reading

    init(id: UUID = UUID(), value: Double, date: Date) {
        self.id = id
        self.value = value
        self.date = date
    }
}
