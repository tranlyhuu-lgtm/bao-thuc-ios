import Foundation

struct Alarm: Identifiable, Codable, Equatable {
    var id = UUID()
    var hour: Int
    var minute: Int
    var label: String
    var soundFile: String
    var isEnabled: Bool
    var repeatsDaily: Bool

    var timeText: String { String(format: "%02d:%02d", hour, minute) }
}

struct SoundOption: Identifiable, Hashable {
    let id: String
    let title: String
    let fileName: String?
    let isCustom: Bool
}

enum SoundLibrary {
    static let builtIn: [SoundOption] = [
        SoundOption(id: "gentle_alarm.wav", title: "Bình minh dịu dàng", fileName: "gentle_alarm.wav", isCustom: false),
        SoundOption(id: "classic_alarm.wav", title: "Chuông cổ điển", fileName: "classic_alarm.wav", isCustom: false),
        SoundOption(id: "digital_alarm.wav", title: "Kỹ thuật số", fileName: "digital_alarm.wav", isCustom: false),
        SoundOption(id: "default", title: "Âm thanh mặc định của iPhone", fileName: nil, isCustom: false)
    ]
}
