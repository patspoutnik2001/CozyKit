import XCTest
import CozyKit
import CozyKitTemplates

final class TemplateTests: XCTestCase {
    func testEmailValidation() {
        XCTAssertTrue(CozyFormValidation.isValidEmail("alex@mail.com"))
        XCTAssertTrue(CozyFormValidation.isValidEmail(" alex@mail.co.uk "))
        for bad in ["", "alex", "alex@", "@mail.com", "alex@mail", "alex@mail.", "a b@c.de", "a@@b.co"] {
            XCTAssertFalse(CozyFormValidation.isValidEmail(bad), bad)
        }
    }

    func testPasswordAndName() {
        XCTAssertTrue(CozyFormValidation.isValidPassword("123456"))
        XCTAssertFalse(CozyFormValidation.isValidPassword("12345"))
        XCTAssertFalse(CozyFormValidation.isValidName("   "))
    }

    func testLevelUpCarriesXPOver() {
        let result = CozyProgression.apply(gain: 40, level: 6, xp: 70, goal: 100)
        XCTAssertEqual(result.level, 7)
        XCTAssertEqual(result.xp, 10)
        XCTAssertEqual(result.levelsGained, 1)
        XCTAssertEqual(CozyProgression.apply(gain: 10, level: 1, xp: 0, goal: 0).levelsGained, 0)
    }

    func testUserAddXP() {
        var user = CozyUser(name: "Alex Morgan", level: 2, xp: 90, xpGoal: 100)
        XCTAssertEqual(user.addXP(30), 1)
        XCTAssertEqual(user.level, 3)
        XCTAssertEqual(user.xp, 20)
    }

    func testUserNames() {
        XCTAssertEqual(CozyUser(name: "Alex Morgan").initials, "AM")
        XCTAssertEqual(CozyUser(name: "alex").initials, "AL")
        XCTAssertEqual(CozyUser(name: "Alex Morgan").firstName, "Alex")
    }

    func testPercent() {
        XCTAssertEqual(CozyProgression.percent(3, of: 4), 75)
        XCTAssertEqual(CozyProgression.percent(1, of: 0), 0)
    }

    func testSamplePathStates() {
        let items = CozySampleData.pathItems(completed: 2)
        XCTAssertEqual(items[0].state, .completed)
        XCTAssertEqual(items[1].state, .completed)
        XCTAssertEqual(items[2].state, .current)
        XCTAssertEqual(items[3].state, .locked)
    }

    func testSampleQuestionsAreValid() {
        for question in CozySampleData.questions {
            XCTAssertTrue(question.options.indices.contains(question.correctIndex), question.prompt)
        }
    }
}
