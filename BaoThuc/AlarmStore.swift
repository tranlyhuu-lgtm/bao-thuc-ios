import Foundation
import Combine

@MainActor
final class AlarmStore: ObservableObject {
    @Published var alarms: [Alarm] = []
    @Published var customSounds: [SoundOption] = []
    private let key = "bao-thuc.alarms"
    private let soundsKey = "bao-thuc.custom-sounds"

    init() {
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([Alarm].self, from: data) { alarms = saved }
        if let data = UserDefaults.standard.data(forKey: soundsKey),
           let saved = try? JSONDecoder().decode([StoredSound].self, from: data) {
            customSounds = saved.map { SoundOption(id: $0.fileName, title: $0.title, fileName: $0.fileName, isCustom: true) }
        }
    }

    func save() {
        UserDefaults.standard.set(try? JSONEncoder().encode(alarms), forKey: key)
    }

    func upsert(_ alarm: Alarm) {
        if let i = alarms.firstIndex(where: { $0.id == alarm.id }) { alarms[i] = alarm } else { alarms.append(alarm) }
        save()
    }

    func delete(_ alarm: Alarm) {
        alarms.removeAll { $0.id == alarm.id }
        save()
    }

    func addCustomSound(title: String, fileName: String) {
        customSounds.append(SoundOption(id: fileName, title: title, fileName: fileName, isCustom: true))
        let saved = customSounds.map { StoredSound(title: $0.title, fileName: $0.fileName ?? $0.id) }
        UserDefaults.standard.set(try? JSONEncoder().encode(saved), forKey: soundsKey)
    }
}

private struct StoredSound: Codable {
    let title: String
    let fileName: String
}
