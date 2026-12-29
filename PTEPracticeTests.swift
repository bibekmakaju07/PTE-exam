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

    func testPerfectRoundHasNoRetries() {
        var score = PracticeScore()
        for question in bank { score.record(question.answer, for: question) }
        XCTAssertEqual(score.correct, bank.count)
        XCTAssertTrue(score.missed.isEmpty)
    }

    func testOnlyIncorrectAnswersAreRetried() throws {
        let first = try XCTUnwrap(bank.first)
        let last = try XCTUnwrap(bank.last)
        var score = PracticeScore()
        score.record(first.answer, for: first)
        score.record((last.answer + 1) % 4, for: last)
        XCTAssertEqual(score.attempts, 2)
        XCTAssertEqual(score.correct, 1)
        XCTAssertEqual(score.missed.map(\.passage), [last.passage])
        var retry = PracticeScore()
        for question in score.missed { retry.record(question.answer, for: question) }
        XCTAssertEqual(retry.correct, 1)
        XCTAssertTrue(retry.missed.isEmpty)
    }
}
