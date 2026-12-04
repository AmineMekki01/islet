// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Islet contributors

import CoreGraphics
import Foundation

/// Finds what Auto-redact covers: emails, phone numbers and card numbers in
/// the words the editor already recognized, and faces. Everything runs on
/// this Mac.
enum ScreenshotRedactionSupport {
    enum Kind: Equatable {
        case email, phone, card, face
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

    /// The character ranges of every email, phone and card number in one line.
    static func matches(in text: String) -> [(Kind, NSRange)] {
        let whole = NSRange(location: 0, length: (text as NSString).length)
        var found: [(Kind, NSRange)] = []
        for match in emailPattern.matches(in: text, range: whole) {
            found.append((.email, match.range))
        }
        for match in cardPattern.matches(in: text, range: whole) {
            let digits = (text as NSString).substring(with: match.range).filter(\.isNumber)
            if (13...19).contains(digits.count), luhnValid(digits) {
                found.append((.card, match.range))
            }
        }
        for match in phoneDetector?.matches(in: text, range: whole) ?? [] {
            let candidate = (text as NSString).substring(with: match.range)
            guard looksLikePhone(candidate),
                  !found.contains(where: { NSIntersectionRange($0.1, match.range).length > 0 })
            else { continue }
            found.append((.phone, match.range))
        }
        return found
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
}
