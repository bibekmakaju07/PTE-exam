import XCTest
@testable import PTEPractice

final class PTEPracticeTests: XCTestCase {
    func testEverySkillHasPracticeMaterial() {
        for kind in SectionKind.allCases {
            XCTAssertGreaterThanOrEqual(bank.filter { $0.kind == kind }.count, 6)
        }
    }

    func testQuestionsHaveValidAnswersAndFeedback() {
        for question in bank {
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
        XCTAssertEqual(exercises.filter { $0.question != nil }.count, bank.count)
        for item in exercises {
            XCTAssertFalse(item.text.isEmpty)
            XCTAssertFalse(item.guide.isEmpty)
            if item.format == .order { XCTAssertEqual(item.parts.count, 4) }
        }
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
