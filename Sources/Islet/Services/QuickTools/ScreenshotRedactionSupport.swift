// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import CoreGraphics
import Foundation

/// Finds what Auto-redact covers: emails, phone numbers, card numbers,
/// IBANs, API keys and passwords, and street addresses in the words the
/// editor already recognized, and faces. Everything runs on
/// this Mac.
enum ScreenshotRedactionSupport {
    enum Kind: Equatable {
        case email, phone, card, iban, secret, address, face
    }

    struct Finding: Equatable {
        let kind: Kind
        let rect: CGRect
    }

    /// Sensitive text, one box per match and line, padded so the blur fully
    /// covers the glyphs.
    static func textFindings(in words: [ScreenshotSupport.RecognizedWord]) -> [Finding] {
        var findings: [Finding] = []
        for lineWords in Dictionary(grouping: words, by: \.line).values {
            let ordered = lineWords.sorted { $0.rect.minX < $1.rect.minX }
            var text = ""
            var ranges: [NSRange] = []
            for word in ordered {
                if !text.isEmpty { text += " " }
                let start = (text as NSString).length
                text += word.text
                ranges.append(NSRange(location: start, length: (word.text as NSString).length))
            }
            for (kind, match) in matches(in: text) {
                let covered = zip(ordered, ranges)
                    .filter { NSIntersectionRange($0.1, match).length > 0 }
                    .map(\.0.rect)
                guard let first = covered.first else { continue }
                let box = covered.dropFirst().reduce(first) { $0.union($1) }
                findings.append(Finding(kind: kind, rect: padded(box, by: 0.15)))
            }
        }
        return findings.sorted { ($0.rect.minY, $0.rect.minX) < ($1.rect.minY, $1.rect.minX) }
    }

    /// The character ranges of everything sensitive in one line. The most
    /// specific kinds go first; a later match that overlaps one is dropped.
    static func matches(in text: String) -> [(Kind, NSRange)] {
        let nsText = text as NSString
        let whole = NSRange(location: 0, length: nsText.length)
        var found: [(Kind, NSRange)] = []
        func add(_ kind: Kind, _ range: NSRange) {
            guard range.length > 0,
                  !found.contains(where: { NSIntersectionRange($0.1, range).length > 0 })
            else { return }
            found.append((kind, range))
        }
        for match in emailPattern.matches(in: text, range: whole) {
            add(.email, match.range)
        }
        for match in secretPattern.matches(in: text, range: whole) {
            add(.secret, match.range)
        }
        // After "Password:" or "API key =", only the value is hidden.
        for match in secretLabelPattern.matches(in: text, range: whole) {
            add(.secret, match.range(at: 1))
        }
        for match in ibanPattern.matches(in: text, range: whole)
        where ibanValid(nsText.substring(with: match.range)) {
            add(.iban, match.range)
        }
        for match in cardPattern.matches(in: text, range: whole) {
            let digits = nsText.substring(with: match.range).filter(\.isNumber)
            if (13...19).contains(digits.count), luhnValid(digits) {
                add(.card, match.range)
            }
        }
        for match in phoneDetector?.matches(in: text, range: whole) ?? []
        where looksLikePhone(nsText.substring(with: match.range)) {
            add(.phone, match.range)
        }
        // The detector also takes some plain phrases for places; an address
        // here has a house number or a postcode.
        for match in addressDetector?.matches(in: text, range: whole) ?? []
        where nsText.substring(with: match.range).contains(where: \.isNumber) {
            add(.address, match.range)
        }
        return found
    }

    /// An IBAN: country, check digits and account, 15 to 34 characters once
    /// spaces are removed, passing the ISO 7064 mod-97 check.
    static func ibanValid(_ candidate: String) -> Bool {
        let compact = candidate.filter { $0 != " " }.uppercased()
        guard (15...34).contains(compact.count) else { return false }
        var remainder = 0
        for character in compact.dropFirst(4) + compact.prefix(4) {
            guard let value = character.wholeNumberValue
                    ?? character.asciiValue.flatMap({ (65...90).contains($0) ? Int($0) - 55 : nil })
            else { return false }
            for digit in String(value) {
                remainder = (remainder * 10 + digit.wholeNumberValue!) % 97
            }
        }
        return remainder == 1
    }

    /// The phone detector also takes dates, IDs and timestamps for numbers.
    /// A phone here has 9 to 15 digits, is not a date, and is either written
    /// with a leading + or grouped the way people write phone numbers.
    static func looksLikePhone(_ candidate: String) -> Bool {
        let digits = candidate.filter(\.isNumber)
        let whole = NSRange(location: 0, length: (candidate as NSString).length)
        guard (9...15).contains(digits.count),
              !candidate.contains("/"),
              datePattern.firstMatch(in: candidate, range: whole) == nil
        else { return false }
        return candidate.hasPrefix("+") || candidate.contains(where: { " -.()".contains($0) })
    }

    static func luhnValid(_ digits: String) -> Bool {
        let values = digits.compactMap(\.wholeNumberValue)
        guard values.count == digits.count, !values.isEmpty else { return false }
        let sum = values.reversed().enumerated().reduce(0) { total, item in
            guard item.offset % 2 == 1 else { return total + item.element }
            let doubled = item.element * 2
            return total + (doubled > 9 ? doubled - 9 : doubled)
        }
        return sum % 10 == 0
    }

    /// A Vision face box (normalized, bottom-left origin) in the editor's
    /// pixel space (top-left origin), with room for hair and chin.
    static func faceRect(_ normalized: CGRect, imageSize: CGSize) -> CGRect {
        let rect = CGRect(x: normalized.minX * imageSize.width,
                          y: (1 - normalized.maxY) * imageSize.height,
                          width: normalized.width * imageSize.width,
                          height: normalized.height * imageSize.height)
        return padded(rect, by: 0.25)
    }

    /// Findings an existing blur or redaction already covers are skipped, so
    /// pressing the button twice adds nothing.
    static func uncovered(_ findings: [Finding], by existing: [CGRect]) -> [Finding] {
        findings.filter { finding in
            !existing.contains { $0.standardized.insetBy(dx: -1, dy: -1).contains(finding.rect) }
        }
    }

    private static func padded(_ rect: CGRect, by fraction: CGFloat) -> CGRect {
        let pad = max(2, min(rect.width, rect.height) * fraction)
        return rect.insetBy(dx: -pad, dy: -pad)
    }

    private static let emailPattern = try! NSRegularExpression(
        pattern: #"[A-Z0-9._%+-]+@[A-Z0-9-]+(?:\.[A-Z0-9-]+)*\.[A-Z]{2,}"#,
        options: .caseInsensitive)
    /// 13 to 19 digits written together, in groups of four (Visa,
    /// Mastercard and most others), or 4-6-5 (American Express).
    private static let cardPattern = try! NSRegularExpression(
        pattern: #"(?<![\d-])(?:\d{13,19}|\d{4}(?:[ -]\d{4}){2,3}(?:[ -]\d{1,3})?|\d{4}[ -]\d{6}[ -]\d{5})(?![\d-])"#)
    /// ISO and day-first dates: 2026-12-04, 04.12.2026, 4-12-26.
    private static let datePattern = try! NSRegularExpression(
        pattern: #"\d{4}[-.]\d{1,2}[-.]\d{1,2}|\d{1,2}[-.]\d{1,2}[-.]\d{2,4}"#)
    private static let phoneDetector = try? NSDataDetector(
        types: NSTextCheckingResult.CheckingType.phoneNumber.rawValue)
    private static let addressDetector = try? NSDataDetector(
        types: NSTextCheckingResult.CheckingType.address.rawValue)
    /// Two letters, two check digits, then the account, grouped by four or not.
    private static let ibanPattern = try! NSRegularExpression(
        pattern: #"(?<![A-Z0-9])[A-Z]{2}\d{2}(?: ?[A-Z0-9]{4}){2,7}(?: ?[A-Z0-9]{1,3})?(?![A-Z0-9])"#)
    /// Keys whose shape gives them away: OpenAI and Anthropic, GitHub, GitLab,
    /// AWS, Slack, Google, Stripe, and JSON web tokens.
    private static let secretPattern = try! NSRegularExpression(pattern: [
        #"\bsk-[A-Za-z0-9_-]{20,}"#,
        #"\b(?:gh[pousr]_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,})"#,
        #"\bglpat-[A-Za-z0-9_-]{20,}"#,
        #"\b(?:AKIA|ASIA)[0-9A-Z]{16}\b"#,
        #"\bxox[abprs]-[A-Za-z0-9-]{10,}"#,
        #"\bAIza[0-9A-Za-z_-]{35}"#,
        #"\b(?:sk|pk|rk)_(?:live|test)_[A-Za-z0-9]{16,}"#,
        #"\beyJ[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}\.[A-Za-z0-9_-]{8,}"#,
    ].joined(separator: "|"))
    /// A value written after a password, secret, token or key label.
    private static let secretLabelPattern = try! NSRegularExpression(
        pattern: #"(?:password|passwd|pwd|passcode|secret|token|api[ _-]?key|mot de passe|passwort|contraseña|senha|parola)\s*[:=]\s*(\S{4,})"#,
        options: .caseInsensitive)
}
