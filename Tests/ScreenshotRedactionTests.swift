// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import CoreGraphics
import Foundation

/// Auto-redact must find emails, phones and card numbers in recognized words,
/// leave ordinary numbers alone, and never add a blur twice.
enum ScreenshotRedactionTests {
    static func run(_ suite: TestSuite) {
        typealias Support = ScreenshotRedactionSupport
        func kinds(_ text: String) -> [Support.Kind] { Support.matches(in: text).map(\.0) }

        suite.expect(kinds("Write to jane.doe+work@example.co.uk today") == [.email],
                     "an email address is found inside a sentence")
        suite.expect(kinds("Card 4242 4242 4242 4242 exp 12/29") == [.card],
                     "a Luhn-valid card number with spaces is a card, not a phone")
        suite.expect(kinds("Order 4242 4242 4242 4241 shipped").isEmpty,
                     "sixteen digits that fail the Luhn check are not a card")
        suite.expect(kinds("Call +1 (415) 555-0132 now") == [.phone],
                     "a formatted phone number is found")
        suite.expect(kinds("Meeting at 10:30, version 2.4.1, total $129.99").isEmpty,
                     "times, versions and prices are left alone")
        suite.expect(kinds("Amex 3782 822463 10005").map { $0 } == [.card],
                     "an American Express number in its 4-6-5 groups is a card")
        suite.expect(kinds("ID 42424242-4242-4242 done").isEmpty,
                     "an ID in other groups is not a card, even when its checksum happens to pass")
        suite.expect(kinds("Due 2026-12-04, ref 20261204").isEmpty && kinds("Tél. 06 12 34 56 78") == [.phone],
                     "dates and bare IDs are not phones, while a grouped number is")
        suite.expect(kinds("IBAN FR76 3000 6000 0112 3456 7890 189") == [.iban]
                        && kinds("Pay to GB82WEST12345698765432") == [.iban],
                     "IBANs are found grouped by four or written together")
        suite.expect(kinds("Ref FR76 3000 6000 0112 3456 7890 188").isEmpty,
                     "a code shaped like an IBAN that fails its check is left alone")
        suite.expect(kinds("export OPENAI_API_KEY sk-proj-abcdefghijklmnop1234567890") == [.secret]
                        && kinds("token ghp_abcdefghijklmnopqrstuvwxyz0123456789") == [.secret]
                        && kinds("AKIAIOSFODNN7EXAMPLE in use") == [.secret],
                     "API keys are found by their shape")
        let labelled = "Password: hunter2!x"
        suite.expect(Support.matches(in: labelled).map { (labelled as NSString).substring(with: $0.1) } == ["hunter2!x"],
                     "after a password label only the value is hidden, not the label")
        suite.expect(kinds("Reset your password in Settings").isEmpty,
                     "the word password alone is not a secret")
        suite.expect(kinds("Ship to 1 Infinite Loop, Cupertino, CA 95014") == [.address],
                     "a street address is found")
        suite.expect(Support.luhnValid("79927398713") && !Support.luhnValid("79927398710"),
                     "the Luhn check accepts the reference number and rejects a changed digit")

        let words = [
            ScreenshotSupport.RecognizedWord(text: "Mail:", rect: CGRect(x: 10, y: 10, width: 40, height: 20), line: 0),
            ScreenshotSupport.RecognizedWord(text: "a@b.io", rect: CGRect(x: 60, y: 10, width: 60, height: 20), line: 0),
            ScreenshotSupport.RecognizedWord(text: "4242", rect: CGRect(x: 10, y: 50, width: 40, height: 20), line: 1),
            ScreenshotSupport.RecognizedWord(text: "4242", rect: CGRect(x: 55, y: 50, width: 40, height: 20), line: 1),
            ScreenshotSupport.RecognizedWord(text: "4242", rect: CGRect(x: 100, y: 50, width: 40, height: 20), line: 1),
            ScreenshotSupport.RecognizedWord(text: "4242", rect: CGRect(x: 145, y: 50, width: 40, height: 20), line: 1),
        ]
        let findings = Support.textFindings(in: words)
        suite.expect(findings.map(\.kind) == [.email, .card],
                     "each line's sensitive text becomes one finding, in reading order")
        suite.expect(findings.first.map { $0.rect.contains(words[1].rect) && !$0.rect.contains(words[0].rect) } == true,
                     "an email's box covers its word and not the label before it")
        suite.expect(findings.last.map { $0.rect.contains(words[2].rect.union(words[5].rect)) } == true,
                     "a card split into four words is covered by one box")
        suite.expect(Support.uncovered(findings, by: findings.map(\.rect)).isEmpty
                        && Support.uncovered(findings, by: []).count == 2,
                     "pressing Auto-redact again adds nothing already blurred")

        let face = Support.faceRect(CGRect(x: 0.5, y: 0.5, width: 0.25, height: 0.25),
                                    imageSize: CGSize(width: 400, height: 200))
        suite.expect(face.contains(CGRect(x: 200, y: 50, width: 100, height: 50)) && face.minY < 50,
                     "a face box is flipped into the editor's top-left space and padded")

        for language in AppLanguage.allCases {
            let strings = FeatureStrings.screenshotRedact(language)
            suite.expect([strings.button, strings.help, strings.nothingFound].allSatisfy { !$0.isEmpty }
                            && strings.doneFormat.components(separatedBy: "%d").count == 2,
                         "Auto-redact texts are complete in \(language.rawValue)")
        }
    }
}
