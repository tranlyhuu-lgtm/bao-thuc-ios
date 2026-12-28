import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @EnvironmentObject private var store: AlarmStore
    @State private var editing: Alarm?
    @State private var showEditor = false
    @State private var showImporter = false
    @State private var customFileName = ""
    @StateObject private var preview = AudioPreview()

    var body: some View {
        NavigationStack {
            List {
                if store.alarms.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "alarm").font(.system(size: 34)).foregroundStyle(.secondary)
                        Text("Chưa có báo thức").font(.headline)
                        Text("Nhấn dấu + để tạo báo thức.").font(.subheadline).foregroundStyle(.secondary)
                    }.frame(maxWidth: .infinity).padding(.vertical, 28)
                } else {
                    ForEach(store.alarms) { alarm in
                        AlarmRow(alarm: alarm) { value in
                            var changed = alarm; changed.isEnabled = value; store.upsert(changed); sync(changed)
                        } onEdit: { editing = alarm }
                    }
                    .onDelete { offsets in offsets.map { store.alarms[$0] }.forEach { NotificationManager.shared.cancel($0) }; offsets.forEach { _ in }; store.alarms.remove(atOffsets: offsets); store.save() }
                }

                Section("Âm thanh tích hợp") {
                    ForEach(SoundLibrary.builtIn + store.customSounds) { sound in
                        HStack { Label(sound.title, systemImage: sound.fileName == nil ? "speaker.wave.2" : "music.note"); Spacer(); Button("Nghe") { preview.play(fileName: sound.fileName) }.buttonStyle(.borderless) }
                    }
                    Button { showImporter = true } label: { Label("Chọn nhạc từ Tệp", systemImage: "plus.circle") }
                }
            }
            .navigationTitle("Báo thức")
            .toolbar { ToolbarItem(placement: .topBarTrailing) { Button { showEditor = true } label: { Image(systemName: "plus") } } }
            .sheet(isPresented: $showEditor) { AlarmEditor(soundOptions: SoundLibrary.builtIn + store.customSounds) { save($0) } }
            .sheet(item: $editing) { alarm in AlarmEditor(alarm: alarm, soundOptions: SoundLibrary.builtIn + store.customSounds) { save($0) } }
            .fileImporter(isPresented: $showImporter, allowedContentTypes: [.audio], allowsMultipleSelection: false) { result in importAudio(result) }
        }
        .task { _ = await NotificationManager.shared.requestPermission() }
        .onDisappear { preview.stop() }
    }

    private func save(_ alarm: Alarm) { store.upsert(alarm); sync(alarm) }

    private func sync(_ alarm: Alarm) {
        Task {
            NotificationManager.shared.cancel(alarm)
            if alarm.isEnabled { try? await NotificationManager.shared.schedule(alarm) }
        }
    }

    private func importAudio(_ result: Result<[URL], Error>) {
        guard case .success(let urls) = result, let url = urls.first else { return }
        let accessed = url.startAccessingSecurityScopedResource(); defer { if accessed { url.stopAccessingSecurityScopedResource() } }
        let name = url.lastPathComponent
        let destination = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent(name)
        do {
            if !FileManager.default.fileExists(atPath: destination.path) { try FileManager.default.copyItem(at: url, to: destination) }
            store.addCustomSound(title: url.deletingPathExtension().lastPathComponent, fileName: name)
            customFileName = name
        } catch { customFileName = "Không thể nhập tệp" }
    }
}

struct AlarmRow: View {
    let alarm: Alarm
    let onToggle: (Bool) -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(alarm.timeText).font(.system(size: 40, weight: .light, design: .rounded))
                Text(alarm.label.isEmpty ? "Báo thức" : alarm.label).fontWeight(.semibold)
                Text(alarm.repeatsDaily ? "Mỗi ngày · \(alarm.soundFile)" : "Một lần · \(alarm.soundFile)").font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Toggle("", isOn: Binding(get: { alarm.isEnabled }, set: onToggle)).labelsHidden()
        }.contentShape(Rectangle()).onTapGesture(perform: onEdit)
    }
}

struct AlarmEditor: View {
    @Environment(\.dismiss) private var dismiss
    @State private var alarm: Alarm
    let soundOptions: [SoundOption]
    let onSave: (Alarm) -> Void

    init(alarm: Alarm? = nil, soundOptions: [SoundOption] = SoundLibrary.builtIn, onSave: @escaping (Alarm) -> Void) {
        _alarm = State(initialValue: alarm ?? Alarm(hour: 7, minute: 0, label: "", soundFile: "gentle_alarm.wav", isEnabled: true, repeatsDaily: true))
        self.soundOptions = soundOptions
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Giờ báo thức", selection: Binding(get: { date }, set: setDate), displayedComponents: .hourAndMinute)
                TextField("Nhãn báo thức", text: $alarm.label)
                Toggle("Lặp hằng ngày", isOn: $alarm.repeatsDaily)
                Picker("Nhạc chuông", selection: $alarm.soundFile) {
                    ForEach(soundOptions) { Text($0.title).tag($0.id) }
                }
                Toggle("Bật báo thức", isOn: $alarm.isEnabled)
                Section { Text("Âm thanh người dùng chọn có thể phát khi app đang mở. Thông báo nền chỉ dùng âm thanh đã đóng gói hoặc âm thanh mặc định của iOS.").font(.footnote).foregroundStyle(.secondary) }
            }
            .navigationTitle(alarm.id == UUID() ? "Thêm báo thức" : "Báo thức")
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Hủy") { dismiss() } }; ToolbarItem(placement: .confirmationAction) { Button("Lưu") { onSave(alarm); dismiss() } } }
        }
    }

    private var date: Date { Calendar.current.date(from: DateComponents(hour: alarm.hour, minute: alarm.minute)) ?? Date() }
    private func setDate(_ value: Date) { alarm.hour = Calendar.current.component(.hour, from: value); alarm.minute = Calendar.current.component(.minute, from: value) }
}
