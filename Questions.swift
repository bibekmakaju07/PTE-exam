import Foundation

enum SectionKind: String, CaseIterable {
    case reading = "Reading", listening = "Listening", blanks = "Fill in the blanks"
    var icon: String {
        switch self {
        case .reading: return "book.fill"
        case .listening: return "headphones"
        case .blanks: return "pencil.line"
        }
    }
}

struct Question {
    let kind: SectionKind
    let passage, prompt: String
    let choices: [String]
    let answer: Int
    let explanation: String

    init(_ kind: SectionKind, _ passage: String, _ prompt: String, _ choices: [String], _ answer: Int, _ explanation: String) {
        self.kind = kind
        self.passage = passage
        self.prompt = prompt
        self.choices = choices
        self.answer = answer
        self.explanation = explanation
    }
}

let bank: [Question] = [
    .init(.reading, "After the library extended its opening hours, visits after sunset doubled. Total daily visits barely changed.", "What most likely happened?", ["The library doubled its membership", "Some visitors switched to evenings", "Morning visits rose sharply", "Evening visits fell"], 1, "If the daily total stayed stable, the extra evening visits likely replaced earlier visits."),
    .init(.reading, "Researchers compared two orchards. One received more water and a different fertiliser. Its trees produced more fruit.", "Why is the effect of water alone unclear?", ["The fruit was never counted", "Both orchards received equal water", "Two conditions changed together", "Neither orchard produced fruit"], 2, "Fertiliser also changed, so it could explain some or all of the difference."),
    .init(.reading, "The city planted trees along busy roads to provide shade. An unexpected benefit was a rise in the number of nesting birds.", "What was the original goal?", ["Provide shade", "Count birds", "Reduce traffic", "Attract wildlife"], 0, "The passage identifies nesting birds as an unexpected benefit."),
    .init(.reading, "A museum digitised its maps to protect fragile originals. Scholars still request the paper copies to study the texture and thickness of the sheets.", "What limitation of digital maps is implied?", ["They cost more to store", "They cannot show roads", "They are hard to find", "They omit some physical properties"], 3, "A scan cannot fully convey how the paper feels or how thick it is."),
    .init(.reading, "Before recommending the new timetable, the committee wants attendance records from winter. Its trial took place during a mild summer.", "Why delay the recommendation?", ["The trial was cancelled", "Seasonal conditions may affect attendance", "Winter records were lost", "Attendance is irrelevant"], 1, "The committee wants to see whether summer results hold in a different season."),
    .init(.reading, "Although the first print run sold out, the publisher ordered only a small second run. Most early buyers had attended the author’s launch event.", "What best describes the publisher’s outlook?", ["Certain demand will grow", "Unaware of sales", "Cautious about wider demand", "Opposed to launch events"], 2, "Strong sales among event attendees may not predict sales to the wider public."),
    .init(.listening, "The seminar will still start at ten. We have moved it from the lecture theatre to the studio opposite the library.", "What changed?", ["The speaker", "The time", "The venue", "The topic"], 2, "The start time stays the same. The studio is the new venue."),
    .init(.listening, "Please submit your outline on Tuesday. The full report is due on Friday, and presentations begin next Monday.", "What is due on Friday?", ["The full report", "The outline", "The slides", "The presentation"], 0, "Tuesday is for the outline and Friday is for the complete report."),
    .init(.listening, "We planned to interview commuters at the station, but construction noise made recording difficult. We used written surveys instead.", "Why did the team change methods?", ["Too few commuters", "A broken printer", "A train delay", "Poor recording conditions"], 3, "Construction noise interfered with the interviews."),
    .init(.listening, "The workshop is free for students. Visitors pay eight dollars. Everyone must reserve a seat online.", "What must students do?", ["Pay eight dollars", "Book online", "Bring a visitor", "Pay at the door"], 1, "Students pay nothing, but the booking requirement applies to everyone."),
    .init(.listening, "The bus normally leaves at quarter past eight. Tomorrow it will leave fifteen minutes earlier to avoid road closures.", "When will the bus leave tomorrow?", ["8:15", "8:30", "8:00", "7:45"], 2, "Fifteen minutes before 8:15 is 8:00."),
    .init(.listening, "Our survey reached more people online, yet the longest and most detailed responses came from participants who received a paper form.", "What advantage did paper forms have?", ["More detailed replies", "Faster delivery", "A larger audience", "Lower costs"], 0, "Online distribution reached more people. Paper prompted fuller answers."),
    .init(.blanks, "The results should be interpreted with ____ because the sample was small.", "Choose the best word.", ["certainty", "caution", "permission", "speed"], 1, "A small sample limits confidence. Interpret with caution means to draw conclusions carefully."),
    .init(.blanks, "By the time the team arrived, the tide ____ already receded.", "Complete the sentence.", ["has", "is", "will", "had"], 3, "The past perfect marks an event completed before another past event."),
    .init(.blanks, "The new policy aims to ____ the gap between urban and rural schools.", "Choose the best verb.", ["narrow", "short", "thinly", "small"], 0, "Narrow the gap is a common expression for reducing a difference."),
    .init(.blanks, "The equipment, along with its spare parts, ____ stored upstairs.", "Choose the correct verb.", ["are", "were", "is", "have"], 2, "Equipment is an uncountable singular subject. The phrase between commas does not change the agreement."),
    .init(.blanks, "____ the heavy rain, every flight departed on time.", "Choose the best connector.", ["Although", "Despite", "Because", "Even"], 1, "Despite takes a noun phrase. Although would require a clause here."),
    .init(.blanks, "The committee postponed the vote until it could ____ the evidence.", "Choose the best word.", ["evaluation", "evaluating", "evaluated", "evaluate"], 3, "A modal verb such as could takes the base form of the next verb.")
]



enum Skill: String, CaseIterable, Identifiable, Codable {
    case speaking = "Speaking", writing = "Writing", reading = "Reading", listening = "Listening"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .speaking: return "mic.fill"
        case .writing: return "pencil.line"
        case .reading: return "book.fill"
        case .listening: return "headphones"
        }
    }
}

enum Format: String, CaseIterable {
    case read = "Read aloud", repeatLine = "Repeat sentence", situation = "Respond to a situation"
    case summary = "Summarize written text", essay = "Write essay"
    case passage = "Reading comprehension", blank = "Fill in the blank", order = "Reorder paragraphs"
    case audio = "Listening comprehension", dictation = "Write from dictation", spoken = "Summarize spoken text"
    var skill: Skill {
        switch self {
        case .read, .repeatLine, .situation: return .speaking
        case .summary, .essay: return .writing
        case .passage, .blank, .order: return .reading
        case .audio, .dictation, .spoken: return .listening
        }
    }
    var plays: Bool { skill == .listening || self == .repeatLine }
    var manual: Bool { skill == .writing || skill == .speaking || self == .spoken }
    var instruction: String {
        switch self {
        case .read: return "Read the passage aloud at a steady pace."
        case .repeatLine: return "Listen and repeat the sentence exactly."
        case .situation: return "Record what you would say in this situation."
        case .summary: return "Summarize in one sentence of 5–75 words."
        case .essay: return "Write 200–300 words. Support your view with examples."
        case .order: return "Tap the sentences in sequence. Tap a numbered sentence to remove it."
        case .dictation: return "Type the sentence you hear."
        case .spoken: return "Summarize the recording in 50–70 words."
        default: return "Choose the best answer."
        }
    }
}

struct Exercise: Identifiable {
    let id: String
    let format: Format
    let text: String
    let guide: String
    var question: Question? = nil
    var parts: [String] { text.components(separatedBy: "|") }
    static func words(_ value: String) -> [String] {
        value.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }
    func matches(_ response: String) -> Bool {
        Self.words(response) == Self.words(text)
    }
}

let exercises: [Exercise] = bank.enumerated().map { index, q in
    let f: Format = q.kind == .reading ? .passage : q.kind == .listening ? .audio : .blank
    return Exercise(id: "sample-\(index)", format: f, text: q.passage, guide: q.explanation, question: q)
} + extraExercises + topics.flatMap(\.items)

struct Attempt: Codable, Identifiable {
    var id = UUID()
    var date = Date()
    let exercise: String
    let skill: Skill
    let passed: Bool
    let manual: Bool
}

struct Journal: Codable {
    var completedDays: Set<Int>? = nil
    var history: [Attempt] = []
    var saved: Set<String> = []
    var goal = 10
    var rate = 0.48
    var today: Int { history.filter { Calendar.current.isDateInToday($0.date) }.count }
    var review: Set<String> {
        history.reduce(into: Set<String>()) { result, item in
            if item.passed { result.remove(item.exercise) } else { result.insert(item.exercise) }
        }
    }
    static func accuracy(_ rows: [Attempt]) -> String {
        let auto = rows.filter { !$0.manual }
        guard !auto.isEmpty else { return "—" }
        return "\(100 * auto.filter(\.passed).count / auto.count)%"
    }
}

func miniMock() -> [Exercise] {
    Format.allCases.compactMap { format in exercises.filter { $0.format == format }.randomElement() }
}

let extraExercises: [Exercise] = [
    Exercise(id: "read-0", format: .read, text: "A city’s busiest streets are rarely its quietest places. Yet a small garden behind a wall can offer a surprising refuge from traffic and conversation.", guide: "Compare your recording with the passage. Check word endings, stress and pauses at punctuation."),
    Exercise(id: "read-1", format: .read, text: "When a planet passes in front of its star, it blocks a small fraction of the light. Repeated dips in brightness can help astronomers estimate the length of its orbit.", guide: "Compare your recording with the passage. Check word endings, stress and pauses at punctuation."),
    Exercise(id: "read-2", format: .read, text: "The exhibition traces the journey of a single letter from a mountain village to a coastal town. Each stamp tells a different part of the story.", guide: "Compare your recording with the passage. Check word endings, stress and pauses at punctuation."),
    Exercise(id: "read-3", format: .read, text: "In a shared workshop, people can borrow tools that they need only once or twice a year. The arrangement saves space as well as money.", guide: "Compare your recording with the passage. Check word endings, stress and pauses at punctuation."),
    Exercise(id: "read-4", format: .read, text: "Researchers measured the temperature at the edge of the forest and again beneath the canopy. The difference was greatest in the early afternoon.", guide: "Compare your recording with the passage. Check word endings, stress and pauses at punctuation."),
    Exercise(id: "read-5", format: .read, text: "Even a carefully designed questionnaire can produce misleading results if the people who respond are unusually interested in the subject.", guide: "Compare your recording with the passage. Check word endings, stress and pauses at punctuation."),
    Exercise(id: "repeatLine-0", format: .repeatLine, text: "The laboratory will be closed for maintenance on Friday.", guide: "Compare your recording with the transcript. Listen for omitted words, word order and rhythm."),
    Exercise(id: "repeatLine-1", format: .repeatLine, text: "Please leave your student card at the reception desk.", guide: "Compare your recording with the transcript. Listen for omitted words, word order and rhythm."),
    Exercise(id: "repeatLine-2", format: .repeatLine, text: "Several important documents were missing from the collection.", guide: "Compare your recording with the transcript. Listen for omitted words, word order and rhythm."),
    Exercise(id: "repeatLine-3", format: .repeatLine, text: "You can find the revised timetable on the department website.", guide: "Compare your recording with the transcript. Listen for omitted words, word order and rhythm."),
    Exercise(id: "repeatLine-4", format: .repeatLine, text: "Our tutor recommended a more detailed analysis of the survey.", guide: "Compare your recording with the transcript. Listen for omitted words, word order and rhythm."),
    Exercise(id: "repeatLine-5", format: .repeatLine, text: "The final lecture has been moved to the main auditorium.", guide: "Compare your recording with the transcript. Listen for omitted words, word order and rhythm."),
    Exercise(id: "dictation-0", format: .dictation, text: "The university offers evening courses in several languages.", guide: "Check every word against the transcript. This practice check ignores capitalization and punctuation."),
    Exercise(id: "dictation-1", format: .dictation, text: "Please submit your application before the end of March.", guide: "Check every word against the transcript. This practice check ignores capitalization and punctuation."),
    Exercise(id: "dictation-2", format: .dictation, text: "Visitors must return their badges when leaving the building.", guide: "Check every word against the transcript. This practice check ignores capitalization and punctuation."),
    Exercise(id: "dictation-3", format: .dictation, text: "The results were published in an international journal.", guide: "Check every word against the transcript. This practice check ignores capitalization and punctuation."),
    Exercise(id: "dictation-4", format: .dictation, text: "A reliable water supply is essential for agriculture.", guide: "Check every word against the transcript. This practice check ignores capitalization and punctuation."),
    Exercise(id: "dictation-5", format: .dictation, text: "Students can borrow laptops from the central library.", guide: "Check every word against the transcript. This practice check ignores capitalization and punctuation."),
    Exercise(id: "situation-0", format: .situation, text: "Your project partner has missed two meetings. Ask them to agree on a realistic schedule.", guide: "Acknowledge their commitments, explain how delays affect the project and suggest two possible meeting times."),
    Exercise(id: "situation-1", format: .situation, text: "The book you need is on loan until after your deadline. Speak to the librarian.", guide: "Name the problem, give the deadline and ask about a digital copy or a short loan."),
    Exercise(id: "situation-2", format: .situation, text: "A lecturer is speaking too quickly for you to take notes. Speak to them after class.", guide: "Explain the difficulty politely and request a slower recap or copies of the slides."),
    Exercise(id: "situation-3", format: .situation, text: "Your flatmate plays music late at night. You have an early exam tomorrow.", guide: "Use a friendly tone, describe the impact and propose headphones or an agreed quiet hour."),
    Exercise(id: "situation-4", format: .situation, text: "Your bus has been delayed and you will miss the start of a job interview. Call the interviewer.", guide: "Introduce yourself, apologize, give an estimated arrival time and ask whether the new time works."),
    Exercise(id: "situation-5", format: .situation, text: "A classmate asks you to send your completed assignment. Offer a different way to help.", guide: "Decline clearly and kindly. Offer to discuss their outline or review a draft."),
    Exercise(id: "order-0", format: .order, text: "A village opened a tool library.|Initially, only gardening tools were available.|Later, residents donated drills and saws.|These additions attracted local furniture makers.", guide: "Start with the opening, follow the time markers and resolve ‘these additions’."),
    Exercise(id: "order-1", format: .order, text: "A sensor detected a leak in the pipe.|The warning reached an engineer by phone.|She closed the nearest valve.|With the flow stopped, repairs could begin.", guide: "Follow the warning to the engineer, then the action that allowed repairs."),
    Exercise(id: "order-2", format: .order, text: "Students collected leaves from five parks.|They pressed the leaves between sheets of paper.|Once dry, the specimens were photographed.|The photographs formed an online catalogue.", guide: "Each step creates the material needed for the next."),
    Exercise(id: "order-3", format: .order, text: "A café introduced reusable cups.|Customers paid a deposit for each cup.|The deposit was refunded on return.|This incentive kept most cups in circulation.", guide: "Introduce the cups before the deposit and the refund before its effect."),
    Exercise(id: "order-4", format: .order, text: "A storm damaged the old footbridge.|The council closed it for inspection.|Inspectors found cracks in three supports.|Their report recommended replacing the bridge.", guide: "The pronouns refer to the bridge and then the inspectors."),
    Exercise(id: "order-5", format: .order, text: "A team recorded birdsong at dawn.|The recordings were divided into short clips.|Volunteers labelled each clip by species.|Those labels helped train a computer model.", guide: "Trace the data from recordings through clips to labels."),
    Exercise(id: "summary-0", format: .summary, text: "A campus replaced its annual parking permits with daily payments. Drivers could now save money each time they walked or took the bus. Within a term, weekday car arrivals fell, although enrollment rose.", guide: "Example: Daily parking charges encouraged students to use alternative transport, reducing car arrivals despite rising enrollment."),
    Exercise(id: "summary-1", format: .summary, text: "Community gardens provide fresh produce, but interviews suggest that food is only one reason people join. New residents value regular contact with neighbours, while older gardeners enjoy teaching practical skills.", guide: "Example: Community gardens offer food, social connections and opportunities for experienced members to share skills."),
    Exercise(id: "summary-2", format: .summary, text: "A museum translated its labels into three languages. Visitor surveys showed greater understanding, yet the longer labels caused congestion. Staff moved detailed translations to handheld guides.", guide: "Example: The museum moved translations to portable guides to preserve comprehension while easing congestion."),
    Exercise(id: "summary-3", format: .summary, text: "An island relies on a single ferry. During storms, deliveries may be delayed for days. Local shops now keep a reserve of basic foods, even though extra storage is expensive.", guide: "Example: Island shops accept extra storage costs to protect food supplies against storm-related ferry delays."),
    Exercise(id: "summary-4", format: .summary, text: "Many students reread their notes before examinations. A class trial found that learners who instead closed their books and recalled the main points remembered more a week later.", guide: "Example: In a classroom trial, recalling key points without notes improved retention compared with rereading."),
    Exercise(id: "summary-5", format: .summary, text: "A town restored a wetland after repeated flooding. The wetland now stores excess rain and releases it gradually. It also provides nesting sites for birds absent from the area for decades.", guide: "Example: Restoring the wetland helped the town manage excess rain and brought back nesting birds."),
    Exercise(id: "essay-0", format: .essay, text: "Should universities require every student to complete a work placement?", guide: "Weigh practical experience against access to paid placements. Give a specific example and defend your conclusion."),
    Exercise(id: "essay-1", format: .essay, text: "Should cities spend more on cycle lanes than on new roads?", guide: "Compare safety, accessibility and cost. Explain which journeys each investment serves."),
    Exercise(id: "essay-2", format: .essay, text: "Does remote work improve the quality of working life?", guide: "Consider flexibility, isolation and boundaries. Explain how the type of job affects your answer."),
    Exercise(id: "essay-3", format: .essay, text: "Should admission to public museums be free?", guide: "Balance wider access with conservation costs and discuss a realistic funding option."),
    Exercise(id: "essay-4", format: .essay, text: "Is group assessment a fair way to measure individual learning?", guide: "Distinguish teamwork from individual mastery and evaluate peer feedback."),
    Exercise(id: "essay-5", format: .essay, text: "Should schools devote more time to practical skills such as budgeting?", guide: "Discuss curriculum tradeoffs and illustrate how practical skills could fit existing subjects."),
    Exercise(id: "spoken-0", format: .spoken, text: "Today I want to discuss a problem with counting cyclists. Our original counter was beside the river. When a safer route opened near the station, the riverside figures fell. We initially thought fewer people were cycling. But interviews suggested a change of route instead. We placed a second counter at the station and discovered that the combined total had actually risen. A single measurement point had given us a misleading view of the whole network.", guide: "Cover the original counter, route change, misleading decline and revised conclusion."),
    Exercise(id: "spoken-1", format: .spoken, text: "Our library trialled extended weekend opening. It was popular, but staffing every floor proved expensive. We looked at where visitors spent their time and found that most wanted quiet desks rather than access to the shelves. We now open only the ground floor on Sunday mornings. Readers can reserve books on Saturday for collection. This arrangement preserves study time while reducing the number of staff required.", guide: "Explain the cost problem, visitor needs, limited opening and advance reservations."),
    Exercise(id: "spoken-2", format: .spoken, text: "When our department stopped printing handouts, paper consumption fell immediately. However, some students found it difficult to annotate long texts on a phone. Others shared a computer at home. We responded by offering printed copies on request and installing a small loan desk for tablets. The lesson was that a policy designed to reduce waste must also consider how different people access material.", guide: "Mention waste reduction, access barriers and both accommodations."),
    Exercise(id: "spoken-3", format: .spoken, text: "An orchard manager asked why some trees produced fewer apples. The team first examined soil samples, which were similar throughout the orchard. They then tracked bees and found fewer visits in the windy northern section. A temporary windbreak increased visits there. Fruit production also improved the following season, although the researchers want another year of observations before drawing firm conclusions.", guide: "Include the soil comparison, bee visits, windbreak and uncertainty."),
    Exercise(id: "spoken-4", format: .spoken, text: "In our first survey we asked residents to rate the bus service online. Most respondents were regular passengers. To understand why other people avoided the bus, we needed to reach them elsewhere. We arranged short interviews at markets and community centres. These interviews revealed that many residents misunderstood the route map. The operator is now testing simpler signs alongside its regular timetable.", guide: "Explain sampling bias, the new interviews and the resulting signage trial."),
    Exercise(id: "spoken-5", format: .spoken, text: "A coastal town wanted to protect its dunes without closing the beach. Researchers mapped the paths visitors used and found that dozens of informal trails crossed fragile plants. The town built two raised walkways and added signs explaining the role of vegetation. Most visitors switched to the walkways. Early surveys show plants returning along several old trails, though recovery is slower near the car park.", guide: "Connect the access goal, damage, walkways, visitor behaviour and uneven recovery.")
]
