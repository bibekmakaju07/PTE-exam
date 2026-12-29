import XCTest
@testable import PTEPractice

final class PTEPracticeTests: XCTestCase {
    func testEverySkillHasPracticeMaterial() {
        for kind in SectionKind.allCases {
            XCTAssertGreaterThanOrEqual(bank.filter { $0.kind == kind }.count, 6)
        }
    }

    func testQuestionsHaveValidAnswersAndFeedback() {
        for question in exercises.compactMap(\.question) {
            XCTAssertTrue(question.choices.indices.contains(question.answer), question.prompt)
            XCTAssertEqual(question.choices.count, 4)
            XCTAssertEqual(Set(question.choices).count, 4)
            for field in question.choices + [question.passage, question.prompt, question.explanation] {
                XCTAssertFalse(field.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
    }

    func testCatalog() {
        XCTAssertEqual(Set(exercises.map(\.id)).count, exercises.count)
        XCTAssertEqual(exercises.filter { $0.question != nil && $0.stage == 0 }.count, bank.count)
        for item in exercises {
            XCTAssertFalse(item.text.isEmpty)
            XCTAssertFalse(item.guide.isEmpty)
            if item.format == .order { XCTAssertEqual(item.parts.count, 4) }
        }
    }

    func testHomeProgress() {
        var log = Journal()
        XCTAssertEqual(log.nextDay, 1)
        log.completedDays = [1, 3]
        XCTAssertEqual(log.nextDay, 2)
        log.completedDays = Set(1...30)
        XCTAssertNil(log.nextDay)
        let now = Date()
        let calendar = Calendar.current
        for offset in [0, 0, -1, -3] {
            var row = Attempt(exercise: "sample-0", skill: .reading, passed: true, manual: false)
            row.date = calendar.date(byAdding: .day, value: offset, to: now)!
            log.history.append(row)
        }
        XCTAssertEqual(log.streak(at: now), 2)
        XCTAssertEqual(log.explored(exercises), 1)
    }

    func testStudyPlan() {
        XCTAssertEqual(StudyDay.tips.count, 30)
        XCTAssertEqual(topics.count, 18)
        XCTAssertEqual(exercises.count, 156)
        let catalog = Set(exercises.map(\.id))
        var coverage = Set<String>()
        for n in 1...30 {
            let day = StudyDay(id: n)
            let set = day.session(Journal())
            let ids = Set(set.map(\.id))
            XCTAssertEqual(ids.count, set.count)
            XCTAssertTrue(ids.isSubset(of: catalog))
            XCTAssertFalse(day.tip.isEmpty)
            XCTAssertFalse(set.isEmpty)
            XCTAssertTrue(set.allSatisfy { $0.stage <= day.stage })
            if day.mock { XCTAssertEqual(set.map(\.format), Format.allCases) }
            coverage.formUnion(ids)
        }
        XCTAssertTrue(Set(topics.flatMap(\.items).map(\.id)).isSubset(of: coverage))
    }

    func testLegacyProgressAndReviewDay() throws {
        let old = Data(#"{"history":[],"saved":[],"goal":10,"rate":0.48}"#.utf8)
        var log = try JSONDecoder().decode(Journal.self, from: old)
        XCTAssertNil(log.completedDays)
        log.history.append(Attempt(exercise: "sample-1", skill: .reading, passed: false, manual: false))
        XCTAssertEqual(StudyDay(id: 29).session(log).first?.id, "sample-1")
    }

    func testMiniMock() {
        let mock = miniMock()
        XCTAssertEqual(mock.map(\.format), Format.allCases)
        XCTAssertEqual(Set(mock.map { $0.format.skill }), Set(Skill.allCases))
    }

    func testDictation() throws {
        let e = try XCTUnwrap(exercises.first { $0.format == .dictation })
        XCTAssertTrue(e.matches(e.text.uppercased() + " !"))
        XCTAssertFalse(e.matches(e.text + " extra"))
        XCTAssertFalse(e.matches(""))
    }

    func testReviewAndAccuracy() throws {
        var journal = Journal()
        journal.history.append(Attempt(exercise: "a", skill: .reading, passed: false, manual: false))
        XCTAssertTrue(journal.review.contains("a"))
        journal.history.append(Attempt(exercise: "a", skill: .reading, passed: true, manual: false))
        journal.history.append(Attempt(exercise: "b", skill: .writing, passed: false, manual: true))
        XCTAssertEqual(journal.review, Set(["b"]))
        XCTAssertEqual(Journal.accuracy(journal.history), "50%")
        journal.saved.insert("a")
        let restored = try JSONDecoder().decode(Journal.self, from: JSONEncoder().encode(journal))
        XCTAssertEqual(restored.saved, journal.saved)
        XCTAssertEqual(restored.history.count, 3)
    }
}
