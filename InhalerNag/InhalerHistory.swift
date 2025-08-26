import Foundation

struct InhalerHistory: Identifiable, Codable {
    var id: UUID = UUID()
    let inhalerID: UUID
    let timeComponent: DateComponents // hour/minute
    let date: Date // when confirmed
    let puffs: Int // number of puffs taken

    init(id: UUID = UUID(), inhalerID: UUID, timeComponent: DateComponents, date: Date, puffs: Int = 1) {
        self.id = id
        self.inhalerID = inhalerID
        self.timeComponent = timeComponent
        self.date = date
        self.puffs = puffs
    }
}
