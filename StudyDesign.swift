import SwiftUI
import CoreText

extension Color {
    init(rgb: Int) {
        self.init(red: Double(rgb >> 16) / 255, green: Double((rgb >> 8) & 255) / 255, blue: Double(rgb & 255) / 255)
    }
    static let forest = Color(rgb: 0x19241F)
    static let panel = Color(rgb: 0x28322D)
    static let lime = Color(rgb: 0xC0FF71)
    static let sky = Color(rgb: 0xD0EBFF)
    static let lemon = Color(rgb: 0xFFF5B3)
    static let rose = Color(rgb: 0xF2A7A3)
    static let lilac = Color(rgb: 0xECDCFF)
}

extension View {
    func panel(_ fill: Color = .panel) -> some View {
        padding(17).frame(maxWidth: .infinity, alignment: .leading)
            .background(fill, in: RoundedRectangle(cornerRadius: 30, style: .continuous))
    }
    func forestList() -> some View {
        scrollContentBackground(.hidden).background(Color.forest.ignoresSafeArea())
            .toolbarBackground(Color.forest, for: .navigationBar)
    }
    func chip() -> some View {
        font(.caption.weight(.medium)).padding(.horizontal, 10).padding(.vertical, 5)
            .background(.white.opacity(0.54), in: Capsule())
    }
}

struct ActionStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(.custom("Anton-Regular", size: 17, relativeTo: .headline))
            .textCase(.uppercase).foregroundColor(.forest)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(Color.lime, in: Capsule()).opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension Journal {
    var activeDates: Set<Date> { Set(history.map { Calendar.current.startOfDay(for: $0.date) }) }
    func streak(at date: Date, calendar: Calendar = .current) -> Int {
        let days = Set(history.map { calendar.startOfDay(for: $0.date) })
        var cursor = calendar.startOfDay(for: date)
        if !days.contains(cursor) { cursor = calendar.date(byAdding: .day, value: -1, to: cursor) ?? cursor }
        var total = 0
        while days.contains(cursor), let previous = calendar.date(byAdding: .day, value: -1, to: cursor) {
            total += 1
            cursor = previous
        }
        return total
    }
    var nextDay: Int? { (1...30).first { completedDays?.contains($0) != true } }
    func explored(_ items: [Exercise]) -> Int {
        let ids = Set(history.map(\.exercise))
        return items.filter { ids.contains($0.id) }.count
    }
}

struct StudyShell: View {
    #if SCREENSHOT_CAPTURE && targetEnvironment(simulator)
    @State private var tab = ["skills": 1, "training": 2, "review": 3, "empty-review": 3, "profile": 4][capturePage] ?? 0
    #else
    @State private var tab = 0
    #endif
    @EnvironmentObject var store: ProgressStore
    @AppStorage("introComplete") var complete = false
    @State private var intro = false
    private let names = ["Home", "Skills", "Practice", "Review", "Profile"]
    private let symbols = ["house", "book.closed", "scope", "bookmark", "person"]
    var body: some View {
        NavigationStack {
            Group {
                switch tab {
                case 1: SkillShelf()
                case 2: Training()
                case 3: Review()
                case 4: Stats()
                default: Dashboard()
                }
            }
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 0) {
                    ForEach(names.indices, id: \.self) { n in
                        Button { tab = n } label: {
                            Image(systemName: symbols[n]).font(.system(size: 19, weight: .medium))
                                .foregroundColor(n == tab ? Color.forest : Color.white)
                                .frame(width: 44, height: 44)
                                .background(n == tab ? Color.lemon : Color.clear, in: Circle())
                                .frame(maxWidth: .infinity).contentShape(Rectangle())
                        }.accessibilityLabel(names[n]).accessibilityAddTraits(n == tab ? .isSelected : [])
                    }
                }.padding(6).frame(maxWidth: 365)
                    .background(Color(rgb: 0x131A17), in: Capsule()).shadow(color: .black.opacity(0.3), radius: 10)
                    .padding(.horizontal, 26).padding(.bottom, 4)
            }
        }.preferredColorScheme(.dark).tint(.lime)
        .onAppear {
            if !complete && store.log.history.isEmpty { intro = true }
        }
        .fullScreenCover(isPresented: $intro) {
            Welcome { complete = true; intro = false }
        }
    }
}

struct StudyPage<Content: View>: View {
    @ViewBuilder var content: () -> Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16, content: content)
                .frame(maxWidth: 620).padding(18).frame(maxWidth: .infinity)
        }.background(Color.forest.ignoresSafeArea()).buttonStyle(.plain)
            .navigationBarTitleDisplayMode(.inline).toolbar(.hidden, for: .navigationBar)
    }
}

struct Headline: View {
    let title: String
    init(_ title: String) { self.title = title }
    var body: some View {
        Text(title.uppercased()).font(.custom("Anton-Regular", size: 29, relativeTo: .title))
    }
}

struct Disc: View {
    let symbol: String
    var color: Color = .sky
    var body: some View {
        Image(systemName: symbol).foregroundColor(.forest).frame(width: 40, height: 40).background(color, in: Circle())
    }
}

struct WeekStrip: View {
    let date: Date
    let dates: Set<Date>
    var body: some View {
        let cal = Calendar.current
        let offset = (cal.component(.weekday, from: date) + 5) % 7
        HStack(spacing: 5) {
            ForEach(0..<7, id: \.self) { i in
                let day = cal.date(byAdding: .day, value: i - offset, to: date) ?? date
                let active = dates.contains(cal.startOfDay(for: day))
                VStack(spacing: 3) {
                    Circle().fill(active ? (i == offset ? Color.forest : Color.lime) : Color.clear).frame(width: 4, height: 4)
                    Text(day.formatted(.dateTime.weekday(.narrow))).font(.caption2)
                    Text(day.formatted(.dateTime.day())).font(.subheadline.bold())
                }.foregroundColor(i == offset ? Color.forest : Color.white)
                    .padding(.bottom, 9).padding(.top, 4).frame(maxWidth: .infinity)
                    .background(i == offset ? Color.lime : Color.panel, in: Capsule())
                    .accessibilityElement(children: .ignore).accessibilityLabel(day.formatted(date: .complete, time: .omitted) + (active ? ", practiced" : ""))
            }
        }
    }
}

struct ExamCard: View {
    @AppStorage("examDate") var stamp = 0.0
    @EnvironmentObject var store: ProgressStore
    #if SCREENSHOT_CAPTURE && targetEnvironment(simulator)
    @State private var editing = capturePage == "date"
    #else
    @State private var editing = false
    #endif
    @State private var draft = Date()
    var body: some View {
        let exam = Date(timeIntervalSince1970: stamp)
        let cal = Calendar.current
        let days = cal.dateComponents([.day], from: cal.startOfDay(for: Date()), to: cal.startOfDay(for: exam)).day ?? 0
        Button {
            draft = max(Date(), exam)
            editing = true
        } label: {
            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text("Next examination").chip()
                    Spacer()
                    Text("\(100 * store.log.explored(exercises) / max(1, exercises.count))% covered").font(.caption)
                }
                Text(stamp == 0 || days < 0 ? "Set your exam date" : days == 0 ? "Exam today" : "\(days) days left").font(.title2.bold())
                Text(stamp == 0 ? "PTE Academic" : "PTE Academic · " + exam.formatted(date: .abbreviated, time: .shortened)).font(.subheadline)
                HStack { Text("Target 80–85").chip(); Text("4 skills").chip() }
            }.foregroundColor(.forest).panel(.lemon)
        }.buttonStyle(.plain).sheet(isPresented: $editing) {
            VStack(spacing: 18) {
                Headline("PTE Academic")
                DatePicker("Exam date", selection: $draft, in: Date()..., displayedComponents: [.date, .hourAndMinute])
                Button("Save date") { stamp = draft.timeIntervalSince1970; editing = false }.buttonStyle(ActionStyle())
                if stamp != 0 { Button("Remove date") { stamp = 0; editing = false } }
                Button("Cancel") { editing = false }
            }.padding(24).presentationDetents([.medium, .large])
        }
    }
}

struct Dashboard: View {
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        StudyPage {
            HStack {
                NavigationLink { Stats() } label: { Disc(symbol: "person.fill", color: .lilac) }.accessibilityLabel("Profile")
                Spacer()
                NavigationLink { LibraryView() } label: { Image(systemName: "magnifyingglass").frame(width: 44, height: 44).background(Color.panel, in: Circle()) }.accessibilityLabel("Search exercises")
                NavigationLink { Review() } label: { Image(systemName: "bookmark").frame(width: 44, height: 44).background(Color.panel, in: Circle()) }.accessibilityLabel("Review")
            }
            TimelineView(.periodic(from: .now, by: 60)) { context in
                let hour = Calendar.current.component(.hour, from: context.date)
                VStack(alignment: .leading, spacing: 6) {
                    Headline(hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening")
                    Text(context.date.formatted(.dateTime.weekday(.wide).day().month(.wide))).foregroundColor(.secondary)
                    WeekStrip(date: context.date, dates: store.log.activeDates)
                }
            }
            ExamCard()
            TodayCard()
            HStack(spacing: 12) {
                NavigationLink { Stats() } label: {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("STREAK").font(.caption)
                        Text("\(store.log.streak(at: Date())) days").bold()
                        Image(systemName: "flame.fill")
                    }.panel(.lilac)
                }
                NavigationLink { MockIntro() } label: {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("MINI MOCK").font(.caption)
                        Text("11 exercises").bold()
                        Label("40 min", systemImage: "timer").font(.caption)
                    }.panel(.sky)
                }
            }.foregroundColor(.forest)
            Text("Your skills").font(.title3.bold())
            SkillGrid(skills: Skill.allCases)
        }
    }
}

struct TodayCard: View {
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        let log = store.log
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Today’s plan").font(.headline)
                    Text("\(log.today) of \(log.goal) daily exercises").font(.caption).foregroundColor(.secondary)
                }
                Spacer()
                NavigationLink("View all") { PlanView() }.font(.caption).padding(8).background(.white.opacity(0.08), in: Capsule())
            }
            ProgressView(value: Double(min(log.today, log.goal)), total: Double(log.goal)).tint(.sky)
            if let n = log.nextDay {
                let day = StudyDay(id: n)
                NavigationLink { DayView(day: day) } label: {
                    HStack {
                        Disc(symbol: "calendar", color: .lemon)
                        VStack(alignment: .leading) {
                            Text(day.title).font(.subheadline.bold())
                            Text("Day \(n) · \(stages[day.stage])").font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                    }
                }
            } else { Label("All 30 days complete", systemImage: "checkmark.circle.fill") }
            NavigationLink { Review() } label: {
                HStack {
                    Disc(symbol: "arrow.counterclockwise", color: .rose)
                    Text("Review mistakes").font(.subheadline)
                    Spacer()
                    Text("\(log.review.count)").foregroundColor(.secondary)
                }
            }
            NavigationLink { LibraryView() } label: {
                HStack {
                    Disc(symbol: "book.closed")
                    Text("Explore exercises").font(.subheadline)
                    Spacer()
                    Image(systemName: "chevron.right")
                }
            }
        }.panel()
    }
}

struct SkillGrid: View {
    let skills: [Skill]
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 136), spacing: 12)], spacing: 12) {
            ForEach(skills) { skill in
                let total = skill.items.count
                let done = store.log.explored(skill.items)
                NavigationLink { LibraryView(skill: skill) } label: {
                    VStack(alignment: .leading, spacing: 7) {
                        Disc(symbol: skill.icon, color: .white.opacity(0.6))
                        Text(skill.rawValue).font(.headline)
                        Text("\(done) / \(total) explored").font(.caption)
                        ProgressView(value: Double(done), total: Double(total)).tint(.forest).environment(\.colorScheme, .light)
                    }.foregroundColor(.forest).panel(skill.tint)
                }.buttonStyle(.plain)
            }
        }
    }
}

struct SkillShelf: View {
    @EnvironmentObject var store: ProgressStore
    @State private var filter = 0
    var body: some View {
        let log = store.log
        let skills = Skill.allCases.filter { skill in
            let n = log.explored(skill.items)
            return filter == 0 || (filter == 1 ? n > 0 && n < skill.items.count : n == 0)
        }
        StudyPage {
            Headline("My skills")
            Text("PTE Academic").foregroundColor(.secondary)
            Picker("Progress", selection: $filter) {
                Text("All").tag(0)
                Text("In progress").tag(1)
                Text("Not started").tag(2)
            }.pickerStyle(.segmented)
            if skills.isEmpty { Text("No skills in this group.").panel() }
            SkillGrid(skills: skills)
            if let last = log.history.last {
                Text("Continue learning").font(.title3.bold())
                NavigationLink { LibraryView(skill: last.skill) } label: {
                    HStack {
                        Disc(symbol: last.skill.icon, color: last.skill.tint)
                        Text(last.skill.rawValue)
                        Spacer()
                        Image(systemName: "play.circle")
                    }.panel()
                }
            }
            NavigationLink { Review(saved: true) } label: {
                HStack {
                    Disc(symbol: "bookmark", color: .lilac)
                    Text("Saved exercises")
                    Spacer()
                    Text("\(log.saved.count)")
                }.panel()
            }
        }
    }
}

struct Training: View {
    @EnvironmentObject var store: ProgressStore
    var body: some View {
        StudyPage {
            Headline("Practice")
            ExamCard()
            Text("Mock tests").font(.title3.bold())
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    NavigationLink { MockIntro() } label: {
                        tile("MIXED", "Mini mock", "11 exercises", .sky)
                    }
                    ForEach([7, 14, 21, 28, 30], id: \.self) { n in
                        NavigationLink { DayView(day: StudyDay(id: n)) } label: {
                            tile(store.log.completedDays?.contains(n) == true ? "DONE" : "DAY \(n)", n == 30 ? "Final rehearsal" : stages[StudyDay(id: n).stage], "11 exercises", .lilac)
                        }
                    }
                }
            }
            NavigationLink { PlanView() } label: {
                HStack {
                    Disc(symbol: "calendar", color: .lime)
                    Text("30-day study plan")
                    Spacer()
                    Text("\(store.log.completedDays?.count ?? 0)/30")
                }.panel()
            }
            Text("Recent results").font(.title3.bold())
            VStack(spacing: 12) {
                if store.log.history.isEmpty { Text("Complete an exercise to see your results.") }
                ForEach(store.log.history.suffix(5).reversed()) { row in
                    HStack {
                        Disc(symbol: row.skill.icon, color: row.skill.tint)
                        VStack(alignment: .leading) {
                            Text(row.skill.rawValue)
                            Text(row.date, style: .date).font(.caption).foregroundColor(.secondary)
                        }
                        Spacer()
                        Text(row.passed ? (row.manual ? "Reviewed" : "Correct") : "Try again").font(.caption)
                    }
                }
            }.panel()
            NavigationLink("Browse all exercises") { LibraryView() }.buttonStyle(ActionStyle())
        }
    }
    func tile(_ tag: String, _ title: String, _ count: String, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(tag).chip()
            Text(title).font(.headline)
            Text(count + " · 40 min  ›").font(.caption)
        }.foregroundColor(.forest).panel(color).frame(width: 181)
    }
}

struct Welcome: View {
    let done: () -> Void
    @EnvironmentObject var store: ProgressStore
    private let choices = [5, 10, 15, 20]
    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                HStack {
                    Spacer()
                    Button("Skip", action: done).foregroundColor(.lime)
                }
                ZStack {
                    Circle().fill(Color.lime).frame(width: 130, height: 130)
                    Image(systemName: "headphones").font(.system(size: 90, weight: .black)).foregroundColor(.forest)
                    Image(systemName: "waveform").font(.largeTitle.bold()).foregroundColor(.forest).offset(y: 10)
                    Image(systemName: "sparkles").font(.largeTitle).foregroundColor(.lemon).offset(x: 85, y: -40)
                }.padding(.vertical, 18).accessibilityHidden(true)
                Headline("Your PTE study plan")
                Text("Choose a daily practice goal. The 30-day plan builds from foundation to expert across four skills.")
                    .multilineTextAlignment(.center).foregroundColor(.secondary)
                VStack(alignment: .leading, spacing: 14) {
                    Text("Exercises per day").font(.headline)
                    Picker("Exercises per day", selection: $store.log.goal) {
                        ForEach(Array(Set(choices + [store.log.goal])).sorted(), id: \.self) { n in
                            Text(String(n)).tag(n)
                        }
                    }.pickerStyle(.segmented)
                }.panel()
                ExamCard()
                Button("Start practicing", action: done).buttonStyle(ActionStyle())
            }.padding(22).frame(maxWidth: 560).frame(maxWidth: .infinity)
        }.background(Color.forest.ignoresSafeArea()).preferredColorScheme(.dark).tint(.lime)
    }
}
