import SwiftUI

struct StudyDay: Identifiable {
    let id: Int
    var stage: Int { min(3, (id - 1) / 7) }
    var slot: Int { (id - 1) % 7 }
    var mock: Bool { id % 7 == 0 || id == 30 }
    var topic: Int? { (8...27).contains(id) && !mock ? (stage - 1) * 6 + slot : nil }
    var title: String {
        if id == 29 { return "Repair recurring mistakes" }
        if id == 30 { return "Final readiness check" }
        if mock { return "Week \(stage + 1) checkpoint" }
        if let i = topic { return themes[i % 6] }
        return ["Baseline and rhythm", "Listening for details", "Grammar and word choice", "Paragraph logic", "Summarize without copying", "Fluency under pressure"][slot]
    }
    var tip: String {
        Self.tips[id - 1]
    }
    static let tips = [
        "Record a first attempt without preparation. List three recurring pronunciation or grammar errors.",
        "Listen once. Note the speaker’s purpose and two details. Compare your notes with the transcript.",
        "Predict the part of speech before reading the choices. Write down five useful word pairs.",
        "Identify the opening sentence, then link pronouns and time markers to their antecedents.",
        "Write one sentence from memory. Check the main claim, supporting detail and word count.",
        "Record once without restarting. Replay and mark pauses that break a phrase.",
        "Take the timed set. Separate missed content from errors caused by time pressure.",
        "Sketch the two lunar motions. Explain the difference without looking at your notes.",
        "Record numbers with their units. Retell the comparison in one breath group per idea.",
        "Distinguish the trigger from the immediate cause. Use both in your spoken response.",
        "Trace two routes from rainfall to storage. Check every preposition in the dictation.",
        "Convert percentages to fractions before explaining the figures aloud.",
        "Explain how a physical structure supports two different functions. Avoid vague words like things.",
        "Use only one playback per listening item. Compare your errors with day 7.",
        "Explain what the analogy captures and where it fails. Plan your essay before writing.",
        "Separate causes of seasonal change from causes of unequal duration. Check comparative language.",
        "Identify two mechanisms. Give each a separate supporting example in your essay.",
        "List the controlled and changing variables. Use a concession in your conclusion.",
        "State the limit of the model. Replace absolute claims with justified qualifications.",
        "Distinguish a proxy measure from an outcome. Defend one success criterion in your essay.",
        "Work without pausing the clock. If possible, use a separate official scored practice test to check your baseline.",
        "Identify the hidden premise before reading the options. Restate it in your own words.",
        "Explain why standardization can introduce bias. Defend an alternative comparison.",
        "Evaluate contradictory indicators. Write a conclusion that states what remains uncertain.",
        "Explain why concentration and total load can move in opposite directions. Check each causal verb.",
        "Distinguish quantities from effects. Revise your weakest paragraph for precision.",
        "Identify two confounders. Explain what a comparison site could and could not establish.",
        "Use one take for each spoken response. After the round, classify each miss by skill and cause.",
        "Redo unresolved mistakes, then the hardest objective drills. Explain the correction before checking feedback.",
        "Use the timed round as a rehearsal. For an 80–85 benchmark, take a fresh Pearson scored practice test separately. Review each skill before choosing your next focus."
    ]

    func session(_ log: Journal) -> [Exercise] {
        let old = exercises.filter { $0.stage == 0 }
        if id == 29 {
            let missed = exercises.filter { log.review.contains($0.id) }
            let drills = exercises.filter { $0.stage == 3 && !$0.format.manual && !log.review.contains($0.id) }
            return Array((missed + drills).prefix(12))
        }
        if mock {
            return Format.allCases.compactMap { format in
                let candidates = exercises.filter { $0.format == format && $0.stage <= stage }
                let highest = candidates.map(\.stage).max() ?? 0
                let pool = candidates.filter { $0.stage == highest }
                return pool.isEmpty ? nil : pool[(stage + (id == 30 ? 1 : 0)) % pool.count]
            }
        }
        if let i = topic {
            let supplement: [Format] = [.order, .summary, .read, .spoken, .order, .summary]
            let options = old.filter { $0.format == supplement[slot] }
            return topics[i].items + [options[(slot + stage) % options.count]]
        }
        let focuses: [[Format]] = [
            [.read, .repeatLine, .passage, .blank, .dictation, .summary],
            [.audio, .repeatLine, .dictation, .spoken, .read, .situation],
            [.blank, .passage, .dictation, .repeatLine, .summary, .essay],
            [.order, .passage, .blank, .read, .audio, .summary],
            [.summary, .spoken, .audio, .dictation, .order, .essay],
            [.situation, .read, .repeatLine, .spoken, .dictation, .essay]
        ]
        return focuses[slot].map { format in old.filter { $0.format == format }[slot] }
    }
}

struct PlanView: View {
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        List {
            Section {
                Text("Target 80–85 overall").font(.title2.bold())
                Text("30 days • 60 minutes daily").bold()
                Text("10 min review · 40 min practice · 10 min corrections. Checkpoints use the full 40 minutes for a mini mock. Repeat a day if needed.")
                ProgressView(value: Double(store.log.completedDays?.count ?? 0), total: 30)
                Text("\(store.log.completedDays?.count ?? 0) of 30 days complete")
                Text("Levels are editorial estimates. Practice accuracy is not a PTE score. Rehearsals reuse drills and cover 11 formats.").font(.footnote)
                Link("Pearson scored practice tests", destination: URL(string: "https://www.pearsonpte.com/pte-academic/preparation/scored-practice-test/")!)
            }
            ForEach(0..<4, id: \.self) { level in
                Section(stages[level]) {
                    ForEach((1...30).map { StudyDay(id: $0) }.filter { $0.stage == level }) { day in
                        NavigationLink { DayView(day: day) } label: {
                            Label("Day \(day.id) · \(day.title)", systemImage: store.log.completedDays?.contains(day.id) == true ? "checkmark.circle.fill" : day.mock ? "timer" : "circle")
                        }
                    }
                }
            }
        }.forestList().navigationTitle("Study plan")
    }
}

struct DayView: View {
    let day: StudyDay
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        let set = day.session(store.log)
        List {
            Section(stages[day.stage]) {
                Text(day.title).font(.title2.bold())
                Text(day.tip)
                Text("Review yesterday’s errors for 10 minutes, practice for 40, then spend 10 correcting mistakes.").font(.footnote)
                if day.stage >= 2 && !day.mock && day.id != 29 {
                    Text("Challenge: listen once and allow 20 minutes for the essay.").font(.footnote)
                }
                NavigationLink(day.mock ? "Start 40-minute mini mock" : "Start daily set") {
                    Round(items: set, timed: day.mock, studyDay: day.id)
                }.buttonStyle(ActionStyle())
                if store.log.completedDays?.contains(day.id) == true { Label("Completed", systemImage: "checkmark.circle.fill") }
            }
            Section("Today’s exercises") {
                ForEach(set) { item in Text(item.format.rawValue) }
            }
            Section("After practice") {
                Text("Revisit missed items in Review. For speaking, check meaning, pauses and endings. For writing, check relevance, structure and grammar.")
                if let i = day.topic {
                    Link("Background reading · \(themes[i % 6])", destination: URL(string: references[i % 6])!)
                }
            }
        }.forestList().navigationTitle("Day \(day.id)")
    }
}
