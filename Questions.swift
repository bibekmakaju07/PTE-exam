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

struct PracticeScore {
    private(set) var attempts = 0
    private(set) var correct = 0
    private(set) var missed: [Question] = []

    mutating func record(_ choice: Int, for question: Question) {
        attempts += 1
        if choice == question.answer {
            correct += 1
        } else {
            missed.append(question)
        }
    }
}
