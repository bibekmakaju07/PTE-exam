import SwiftUI
import AVFoundation

final class ProgressStore: ObservableObject {
    @Published var log: Journal {
        didSet {
            if let data = try? JSONEncoder().encode(log) { UserDefaults.standard.set(data, forKey: "journal.v1") }
        }
    }
    init() {
        log = (try? JSONDecoder().decode(Journal.self, from: UserDefaults.standard.data(forKey: "journal.v1") ?? Data())) ?? Journal()
    }
    func bookmark(_ id: String) {
        if log.saved.contains(id) { log.saved.remove(id) } else { log.saved.insert(id) }
    }
}

@main
struct PracticeApp: App {
    @StateObject private var store = ProgressStore()
    var body: some Scene {
        WindowGroup {
            TabView {
                NavigationStack { Dashboard() }.tabItem { Label("Today", systemImage: "sun.max.fill") }
                NavigationStack { LibraryView() }.tabItem { Label("Practice", systemImage: "square.grid.2x2.fill") }
                NavigationStack { PlanView() }.tabItem { Label("Plan", systemImage: "calendar") }
                NavigationStack { Review() }.tabItem { Label("Review", systemImage: "bookmark.fill") }
                NavigationStack { Stats() }.tabItem { Label("Progress", systemImage: "chart.bar.fill") }
            }.environmentObject(store).tint(.indigo)
        }
    }
}

extension Skill {
    var tint: Color {
        switch self {
        case .speaking: return .indigo
        case .writing: return .orange
        case .reading: return .teal
        case .listening: return .pink
        }
    }
    var items: [Exercise] { exercises.filter { $0.format.skill == self } }
}

struct Dashboard: View {
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("DAILY GOAL").font(.caption.bold()).tracking(2)
                        Text("\(store.log.today) of \(store.log.goal)").font(.largeTitle.bold())
                        Text("exercises completed").font(.subheadline)
                    }
                    Spacer()
                    ZStack {
                        Circle().stroke(.white.opacity(0.2), lineWidth: 8)
                        Circle().trim(from: 0, to: min(1, CGFloat(store.log.today) / CGFloat(store.log.goal)))
                            .stroke(.mint, style: StrokeStyle(lineWidth: 8, lineCap: .round)).rotationEffect(.degrees(-90))
                        Image(systemName: "bolt.fill").font(.title)
                    }.frame(width: 76, height: 76)
                }.padding(24).foregroundColor(.white)
                    .background(LinearGradient(colors: [.indigo, Color(red: 0.09, green: 0.12, blue: 0.32)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 26))
                NavigationLink { PlanView() } label: {
                    Label("30-day plan · Target 80–85", systemImage: "calendar")
                        .font(.headline).padding(.horizontal, 6)
                }
                NavigationLink { MockIntro() } label: {
                    HStack {
                        Image(systemName: "timer").font(.title)
                        VStack(alignment: .leading) {
                            Text("Timed mini mock").font(.headline)
                            Text("11 exercises • 40 minutes").font(.subheadline)
                        }
                        Spacer()
                        Image(systemName: "arrow.right.circle.fill").font(.title)
                    }.padding().background(.indigo.opacity(0.1), in: RoundedRectangle(cornerRadius: 18))
                }
                Text("Train a skill").font(.title2.bold())
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 140))], spacing: 14) {
                    ForEach(Skill.allCases) { skill in
                        NavigationLink { LibraryView(skill: skill) } label: {
                            VStack(alignment: .leading, spacing: 8) {
                                Image(systemName: skill.icon).foregroundColor(skill.tint).font(.title2)
                                Text(skill.rawValue).font(.headline)
                                Text("\(skill.items.count) exercises").font(.caption).foregroundColor(.secondary)
                            }.frame(maxWidth: .infinity, alignment: .leading).padding()
                                .background(skill.tint.opacity(0.11), in: RoundedRectangle(cornerRadius: 18))
                        }.buttonStyle(.plain)
                    }
                }
                Text("Independent PTE Academic practice. Results reflect practice responses only.").font(.footnote).foregroundColor(.secondary)
            }.padding()
        }.navigationTitle("PTE Practice")
    }
}

struct MockIntro: View {
    var body: some View {
        List {
            Section("40 minutes • 11 exercises") {
                Text("One random exercise per format. The clock keeps running in the background. Feedback appears after each answer. Leaving ends the session.")
                Text("Use headphones and allow microphone access for speaking. You can also speak aloud and self-review without recording.")
                Text("This shortened practice round uses its own timing and is not a full exam simulation.")
            }
            NavigationLink("Start timed practice") { Round(items: miniMock(), timed: true) }
        }.navigationTitle("Mini mock")
    }
}

struct LibraryView: View {
    var skill: Skill? = nil
    @State private var query = ""
    var body: some View {
        List {
            ForEach(Skill.allCases.filter { skill == nil || $0 == skill }) { section in
                Section(section.rawValue) {
                    ForEach(Format.allCases.filter { $0.skill == section && (query.isEmpty || $0.rawValue.localizedCaseInsensitiveContains(query)) }, id: \.self) { format in
                        let set = section.items.filter { $0.format == format }
                        NavigationLink {
                            List {
                                NavigationLink("Practice all in random order") { Round(items: set.shuffled()) }
                                ForEach(0..<4, id: \.self) { level in
                                    let group = set.filter { $0.stage == level }
                                    if !group.isEmpty {
                                        Section(stages[level]) {
                                            NavigationLink("Start level (\(group.count))") { Round(items: group.shuffled()) }
                                            Rows(items: group)
                                        }
                                    }
                                }
                            }.navigationTitle(format.rawValue)
                        } label: {
                            Label(format.rawValue, systemImage: section.icon)
                        }
                    }
                }
            }
        }.navigationTitle(skill?.rawValue ?? "Practice").searchable(text: $query, prompt: "Find a task type")
    }
}

struct Rows: View {
    let items: [Exercise]
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        ForEach(items) { e in
            NavigationLink { Round(items: [e]) } label: {
                VStack(alignment: .leading, spacing: 5) {
                    Text(e.format.rawValue).font(.subheadline.bold())
                    Text(e.format.plays || e.format == .order ? "Exercise \((exercises.firstIndex { $0.id == e.id } ?? 0) + 1)" : e.text)
                        .foregroundColor(.secondary).lineLimit(2)
                }
            }.swipeActions {
                Button(store.log.saved.contains(e.id) ? "Unsave" : "Save") { store.bookmark(e.id) }.tint(.indigo)
            }
        }
    }
}

struct Review: View {
    @EnvironmentObject var store: ProgressStore
    @State private var saved = false
    var body: some View {
        let ids = saved ? store.log.saved : store.log.review
        let set = exercises.filter { ids.contains($0.id) }
        List {
            Picker("List", selection: $saved) {
                Text("Try again").tag(false)
                Text("Saved").tag(true)
            }.pickerStyle(.segmented)
            if set.isEmpty {
                Text(saved ? "Tap the bookmark during practice to save an exercise." : "Missed answers and tasks you mark for another try will appear here.")
            } else {
                NavigationLink("Practice all (\(set.count))") { Round(items: set) }
                Rows(items: set)
            }
        }.navigationTitle("Review")
    }
}

struct Stats: View {
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        List {
            Section("All practice") {
                LabeledContent("Exercises attempted", value: "\(store.log.history.count)")
                LabeledContent("Automatic accuracy", value: Journal.accuracy(store.log.history))
                LabeledContent("Self-reviewed", value: "\(store.log.history.filter(\.manual).count)")
                ForEach(Skill.allCases) { skill in
                    let rows = store.log.history.filter { $0.skill == skill }
                    let done = Set(rows.map(\.exercise)).count
                    VStack(alignment: .leading) {
                        LabeledContent(skill.rawValue, value: "\(done) / \(skill.items.count) explored")
                        ProgressView(value: Double(done), total: Double(skill.items.count)).tint(skill.tint)
                    }
                }
            }
            Section("Preferences") {
                Stepper("Daily goal: \(store.log.goal)", value: $store.log.goal, in: 1...60)
                Text("Listening speed")
                Slider(value: $store.log.rate, in: 0.35...0.6, step: 0.01)
            }
            Section("Last 20 attempts") {
                ForEach(store.log.history.suffix(20).reversed()) { row in
                    VStack(alignment: .leading) {
                        Text("\(row.skill.rawValue) • \(row.passed ? (row.manual ? "Self-reviewed" : "Correct") : "Try again")")
                        Text(row.date, style: .date).font(.caption).foregroundColor(.secondary)
                    }
                }
            }
        }.navigationTitle("Progress")
    }
}

final class Voice: ObservableObject {
    let speech = AVSpeechSynthesizer()
    let url = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".m4a")
    var recorder: AVAudioRecorder?
    var player: AVAudioPlayer?
    @Published var recording = false
    @Published var ready = false
    @Published var error = ""
    var active = true
    @Published var waiting = false

    func listen(_ text: String, rate: Double) {
        player?.stop()
        speech.stopSpeaking(at: .immediate)
        let line = AVSpeechUtterance(string: text)
        line.voice = AVSpeechSynthesisVoice(language: "en-GB")
        line.rate = Float(rate)
        speech.speak(line)
    }

    func start() {
        speech.stopSpeaking(at: .immediate)
        player?.stop()
        waiting = true
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] allowed in
            DispatchQueue.main.async {
                guard let self = self, self.active, !self.recording else { return }
                self.waiting = false
                guard allowed else {
                    self.error = "Microphone unavailable. Allow access in Settings or practice aloud."
                    return
                }
                do {
                    self.error = ""
                    self.ready = false
                    let session = AVAudioSession.sharedInstance()
                    try session.setCategory(.playAndRecord, options: [.defaultToSpeaker, .allowBluetooth])
                    try session.setActive(true)
                    let mic = try AVAudioRecorder(url: self.url, settings: [
                        AVFormatIDKey: Int(kAudioFormatMPEG4AAC), AVSampleRateKey: 44100,
                        AVNumberOfChannelsKey: 1
                    ])
                    self.recorder = mic
                    self.recording = mic.record()
                    if !self.recording { self.error = "Could not start recording." }
                } catch { self.error = error.localizedDescription }
            }
        }
    }

    func stop() {
        recorder?.stop()
        ready = FileManager.default.fileExists(atPath: url.path)
        recording = false
    }

    func replay() {
        speech.stopSpeaking(at: .immediate)
        do {
            player = try AVAudioPlayer(contentsOf: url)
            if player?.play() != true { error = "Could not play this recording." }
        } catch { self.error = error.localizedDescription }
    }

    func clear() {
        active = false
        speech.stopSpeaking(at: .immediate)
        player?.stop()
        recorder?.stop()
        if recorder != nil { try? AVAudioSession.sharedInstance().setActive(false) }
        try? FileManager.default.removeItem(at: url)
    }
}

struct Round: View {
    @EnvironmentObject var store: ProgressStore
    @Environment(\.dismiss) var dismiss
    @State var items: [Exercise]
    var timed = false
    var studyDay: Int? = nil
    @State private var index = 0
    @State private var results: [Attempt] = []
    @State private var deadline: Date?
    @State private var expired = false

    var body: some View {
        VStack(spacing: 10) {
            if index < items.count && !expired {
                HStack {
                    Text("\(index + 1) / \(items.count)").bold()
                    Spacer()
                    if let end = deadline { Text(end, style: .timer).monospacedDigit() }
                    Button { store.bookmark(items[index].id) } label: {
                        Image(systemName: store.log.saved.contains(items[index].id) ? "bookmark.fill" : "bookmark")
                    }.accessibilityLabel("Toggle bookmark")
                }.padding(.horizontal)
                ProgressView(value: Double(results.count), total: Double(items.count)).padding(.horizontal)
                ExerciseScreen(e: items[index], submit: { passed in
                    if let end = deadline, end <= Date() { expired = true; return }
                    let item = items[index]
                    let row = Attempt(exercise: item.id, skill: item.format.skill, passed: passed, manual: item.format.manual)
                    results.append(row)
                    store.log.history.append(row)
                    if let day = studyDay, results.count == items.count {
                        var days = store.log.completedDays ?? []
                        days.insert(day)
                        store.log.completedDays = days
                    }
                }, advance: { index += 1 }).id(index)
            } else {
                List {
                    Section(expired ? "Time is up" : "Session complete") {
                        LabeledContent("Completed", value: "\(results.count) / \(items.count)")
                        LabeledContent("Automatic accuracy", value: Journal.accuracy(results))
                        LabeledContent("Self-reviewed", value: "\(results.filter(\.manual).count)")
                        Text("Self-reviews are excluded from accuracy.").font(.footnote)
                    }
                    let retry = items.filter { item in !results.contains { $0.exercise == item.id && $0.passed } }
                    if !retry.isEmpty {
                        NavigationLink("Retry missed or unfinished (\(retry.count))") { Round(items: retry) }
                    }
                    Button("Finish") { dismiss() }
                }
            }
        }
        .navigationTitle(timed ? "Mini mock" : "Practice").navigationBarTitleDisplayMode(.inline)
        .task {
            guard timed else { return }
            if deadline == nil { deadline = Date().addingTimeInterval(2400) }
            while !Task.isCancelled && index < items.count {
                if let end = deadline, Date() >= end { expired = true; return }
                do { try await Task.sleep(nanoseconds: 500_000_000) } catch { return }
            }
        }
    }
}

struct ExerciseScreen: View {
    let e: Exercise
    let submit: (Bool) -> Void
    let advance: () -> Void
    @EnvironmentObject var store: ProgressStore
    @Environment(\.scenePhase) var phase
    @StateObject private var voice = Voice()
    @State private var selection: Int?
    @State private var response = ""
    @State private var order: [Int] = []
    @State private var shuffled: [Int] = []
    @State private var revealed = false
    @State private var passed: Bool?
    @FocusState private var editing: Bool

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Label(e.format.rawValue, systemImage: e.format.skill.icon).font(.title2.bold()).foregroundColor(e.format.skill.tint)
                    Text(stages[e.stage]).font(.caption.bold()).foregroundColor(.secondary)
                    Text(e.question?.prompt ?? e.format.instruction).font(.headline)
                    if e.format.plays {
                        Button { voice.listen(e.text, rate: store.log.rate) } label: {
                            Label("Play audio", systemImage: "speaker.wave.2.fill")
                        }.disabled(voice.recording)
                    } else if e.format != .order {
                        Text(e.text).lineSpacing(5)
                    }
                    input
                    if revealed { feedback.id("feedback") }
                }.padding().frame(maxWidth: 680, alignment: .leading)
            }.scrollDismissesKeyboard(.interactively)
            .onChange(of: revealed) { _ in
                withAnimation { proxy.scrollTo("feedback", anchor: .bottom) }
            }
        }.buttonStyle(.bordered)
        .safeAreaInset(edge: .bottom) { controls.padding().background(.regularMaterial) }
        .onAppear { shuffled = Array(e.parts.indices).shuffled() }
        .onDisappear { voice.clear() }
        .onChange(of: phase) { state in
            if state != .active && voice.recording { voice.stop() }
        }
    }

    @ViewBuilder var input: some View {
        if let q = e.question {
            ForEach(q.choices.indices, id: \.self) { i in
                Button {
                    if !revealed { selection = i }
                } label: {
                    HStack {
                        Image(systemName: revealed && i == q.answer ? "checkmark.circle.fill" : selection == i ? "largecircle.fill.circle" : "circle")
                        Text(q.choices[i]).multilineTextAlignment(.leading)
                        Spacer()
                    }.padding(.vertical, 6)
                }.tint(revealed && i == q.answer ? Color.green : Color.indigo)
            }
        } else if e.format == .order {
            ForEach(order + shuffled.filter { !order.contains($0) }, id: \.self) { i in
                Button {
                    guard !revealed else { return }
                    if order.contains(i) { order.removeAll { $0 == i } } else { order.append(i) }
                } label: {
                    HStack {
                        Text(order.firstIndex(of: i).map { String($0 + 1) } ?? "+").bold()
                        Text(e.parts[i]).multilineTextAlignment(.leading)
                        Spacer()
                    }
                }
            }
        } else if e.format.skill == .speaking {
            if !revealed {
                Button(voice.recording ? "Stop recording" : voice.ready ? "Record again" : "Record response") {
                    if voice.recording { voice.stop() } else { voice.start() }
                }.disabled(voice.waiting)
            }
            if voice.ready { Button("Replay my response") { voice.replay() } }
            if !voice.error.isEmpty { Text(voice.error).foregroundColor(.red) }
            Text("You can practice aloud without recording. Audio stays on this device and is removed when you leave this question.").font(.footnote)
        } else {
            TextField("Write your response", text: $response, axis: .vertical)
                .lineLimit(5...18).textFieldStyle(.roundedBorder).focused($editing)
                .autocorrectionDisabled().disabled(revealed)
            Text("\(response.split(whereSeparator: { $0.isWhitespace }).count) words").font(.caption)
        }
    }

    @ViewBuilder var feedback: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let ok = passed {
                Text(ok ? (e.format.manual ? "Self-reviewed" : "Correct") : "Try again").font(.headline)
            } else { Text("Review your response").font(.headline) }
            if e.format.plays { Text(e.text) }
            if let q = e.question { Text("Answer: " + q.choices[q.answer]).bold() }
            if e.format == .order { Text(e.parts.joined(separator: " ")) }
            Text(e.guide)
            if let i = e.topicNumber {
                Link("Background · " + themes[i % 6], destination: URL(string: references[i % 6])!)
            }
        }.padding().frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.indigo.opacity(0.09), in: RoundedRectangle(cornerRadius: 16))
    }

    var incomplete: Bool {
        if e.question != nil { return selection == nil }
        if e.format == .order { return order.count != e.parts.count }
        if e.format.skill == .speaking { return voice.recording || voice.waiting }
        return Exercise.words(response).isEmpty
    }

    func finish(_ ok: Bool) {
        guard passed == nil else { return }
        passed = ok
        submit(ok)
    }

    @ViewBuilder var controls: some View {
        if passed != nil {
            Button("Continue", action: advance).buttonStyle(.borderedProminent)
        } else if revealed {
            HStack {
                Button("Needs practice") { finish(false) }
                Button("Satisfied") { finish(true) }.buttonStyle(.borderedProminent)
            }
        } else {
            Button(e.format.manual ? "Show review guide" : "Check answer") {
                editing = false
                revealed = true
                if let q = e.question { finish(selection == q.answer) }
                else if e.format == .order { finish(order == Array(e.parts.indices)) }
                else if e.format == .dictation { finish(e.matches(response)) }
            }.buttonStyle(.borderedProminent).disabled(incomplete)
        }
    }
}
