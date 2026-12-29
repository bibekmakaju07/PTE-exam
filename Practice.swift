import SwiftUI
import AVFoundation

@main
struct PracticeApp: App {
    var body: some Scene {
        WindowGroup { Home().tint(.indigo) }
    }
}

struct Home: View {
    @AppStorage("attempts") var attempts = 0
    @AppStorage("correct") var correct = 0

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        Quiz(items: bank.shuffled())
                    } label: {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Mixed practice", systemImage: "shuffle").font(.title2.bold())
                            Text("All \(bank.count) questions • Start session")
                            Divider().overlay(.white.opacity(0.4))
                            Text(attempts == 0 ? "Complete a question to track your accuracy." :
                                "All attempts  ·  \(correct)/\(attempts) correct  ·  \(100 * correct / max(1, attempts))%")
                                .font(.subheadline)
                        }.padding(.vertical, 12).foregroundColor(.white)
                    }.listRowBackground(LinearGradient(colors: [.indigo, Color(red: 0.14, green: 0.16, blue: 0.39)], startPoint: .topLeading, endPoint: .bottomTrailing))
                }
                Section("Practice by skill") {
                    ForEach(SectionKind.allCases, id: \.self) { kind in
                        let set = bank.filter { $0.kind == kind }
                        NavigationLink {
                            Quiz(items: set.shuffled())
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: kind.icon).foregroundColor(.indigo)
                                    .frame(width: 44, height: 44).background(.indigo.opacity(0.12), in: Circle())
                                VStack(alignment: .leading) {
                                    Text(kind.rawValue).font(.headline)
                                    Text("\(set.count) questions").font(.subheadline).foregroundColor(.secondary)
                                }
                            }.padding(.vertical, 6)
                        }
                    }
                }
                Text("Independent practice material. Accuracy includes retries and is not an official PTE score.")
                    .font(.footnote).foregroundColor(.secondary).listRowBackground(Color.clear)
            }.navigationTitle("PTE Practice")
        }
    }
}

struct Quiz: View {
    @Environment(\.dismiss) var dismiss
    @AppStorage("attempts") var attempts = 0
    @AppStorage("correct") var correct = 0
    @State var items: [Question]
    @State private var index = 0
    @State private var selected: Int?
    @State private var score = PracticeScore()
    @State private var speaker = AVSpeechSynthesizer()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if index < items.count {
                    let q = items[index]
                    Text("\(q.kind.rawValue)  •  \(index + 1) of \(items.count)").font(.subheadline.bold())
                    ProgressView(value: Double(index + (selected == nil ? 0 : 1)), total: Double(items.count))
                    if q.kind == .listening {
                        Button {
                            speaker.stopSpeaking(at: .immediate)
                            let line = AVSpeechUtterance(string: q.passage)
                            line.voice = AVSpeechSynthesisVoice(language: "en-GB")
                            speaker.speak(line)
                        } label: { Label("Play audio", systemImage: "speaker.wave.2.fill") }
                        .buttonStyle(.bordered)
                    }
                    if q.kind != .listening || selected != nil {
                        Text(q.passage).lineSpacing(5)
                    }
                    Text(q.prompt).font(.title3.bold())
                    ForEach(q.choices.indices, id: \.self) { i in
                        choice(q, i)
                    }
                    if let pick = selected {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(pick == q.answer ? "Correct" : "Answer: " + q.choices[q.answer]).font(.headline)
                            Text(q.explanation)
                        }.padding().frame(maxWidth: .infinity, alignment: .leading)
                            .background(.indigo.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
                    }
                } else {
                    Image(systemName: "flag.checkered").font(.largeTitle).foregroundColor(.indigo)
                    Text("Session complete").font(.title.bold())
                    Text("\(score.correct) of \(items.count) correct").font(.title2)
                    if !score.missed.isEmpty {
                        Button("Retry missed questions (\(score.missed.count))") {
                            items = score.missed.shuffled()
                            score = PracticeScore()
                            index = 0
                        }.buttonStyle(.borderedProminent)
                    }
                    Button("Back to practice") { dismiss() }.buttonStyle(.bordered)
                }
            }.padding(20).frame(maxWidth: 640, alignment: .leading)
        }
        .id(index)
        .safeAreaInset(edge: .bottom) {
            if selected != nil {
                Button {
                    speaker.stopSpeaking(at: .immediate)
                    selected = nil
                    index += 1
                } label: {
                    Text(index + 1 == items.count ? "See results" : "Next question").frame(maxWidth: .infinity)
                }.buttonStyle(.borderedProminent).controlSize(.large).padding().background(.regularMaterial)
            }
        }
        .navigationTitle("Practice").navigationBarTitleDisplayMode(.inline)
        .onDisappear { speaker.stopSpeaking(at: .immediate) }
    }

    func choice(_ q: Question, _ i: Int) -> some View {
        let right = selected != nil && i == q.answer
        let wrong = selected == i && i != q.answer
        let color: Color = right ? .green : wrong ? .red : .indigo
        return Button {
            guard selected == nil else { return }
            selected = i
            attempts += 1
            score.record(i, for: q)
            if i == q.answer { correct += 1 }
        } label: {
            HStack {
                Text(q.choices[i]).multilineTextAlignment(.leading)
                Spacer()
                Image(systemName: right ? "checkmark.circle.fill" : wrong ? "xmark.circle.fill" : "circle")
                    .foregroundColor(color)
            }.padding().background(color.opacity(0.08), in: RoundedRectangle(cornerRadius: 14))
        }.buttonStyle(.plain).disabled(selected != nil)
    }
}
