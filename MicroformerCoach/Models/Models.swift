import SwiftUI

// MARK: - Springs

/// A single spring color available on a microformer carriage.
/// `tension` is a relative descriptor used for sorting and the animated
/// diagram; it is intentionally coarse because real machines vary.
enum SpringColor: String, Codable, CaseIterable, Identifiable {
    case black
    case white
    case grey
    case red
    case yellow

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    /// Relative tension, 1 (lightest) ... 3 (heaviest). Used for the
    /// carriage-resistance hint in the animation, not as a fitness claim.
    var tension: Int {
        switch self {
        case .white, .grey: return 1
        case .black, .yellow: return 2
        case .red: return 3
        }
    }

    var swatch: Color {
        switch self {
        case .black: return Color(white: 0.18)
        case .white: return Color(white: 0.92)
        case .grey: return Color(white: 0.55)
        case .red: return Color(red: 0.80, green: 0.18, blue: 0.18)
        case .yellow: return Color(red: 0.90, green: 0.74, blue: 0.10)
        }
    }
}

/// A quantity of one spring color, e.g. "1 black" or "2 white".
struct Spring: Codable, Hashable, Identifiable {
    var color: SpringColor
    var count: Int

    var id: String { "\(color.rawValue)-\(count)" }

    var summary: String {
        "\(count) \(color.displayName.lowercased())"
    }
}

/// The full spring configuration for a segment. `note` carries any extra
/// instructor guidance (e.g. "add for resistance").
struct SpringSetting: Codable, Hashable {
    var springs: [Spring]
    var note: String?

    /// Human readable summary such as "1 black + 1 white".
    var summary: String {
        guard !springs.isEmpty else { return "No springs" }
        return springs.map(\.summary).joined(separator: " + ")
    }

    /// Total relative load, used to detect spring changes between segments
    /// and to drive the resistance hint in the animation.
    var totalTension: Int {
        springs.reduce(0) { $0 + $1.color.tension * max($1.count, 1) }
    }

    static let none = SpringSetting(springs: [], note: nil)

    static func single(_ color: SpringColor, count: Int = 1, note: String? = nil) -> SpringSetting {
        SpringSetting(springs: [Spring(color: color, count: count)], note: note)
    }
}

// MARK: - Movement classification

/// Drives the animated movement placeholder and library iconography.
enum MovementType: String, Codable, CaseIterable, Identifiable {
    case core
    case lunge
    case plank
    case arms
    case obliques
    case innerThigh
    case glute
    case generic

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .innerThigh: return "Inner Thigh"
        default: return rawValue.capitalized
        }
    }

    var systemImage: String {
        switch self {
        case .core: return "figure.core.training"
        case .lunge: return "figure.strengthtraining.functional"
        case .plank: return "figure.mind.and.body"
        case .arms: return "dumbbell"
        case .obliques: return "figure.flexibility"
        case .innerThigh: return "figure.cooldown"
        case .glute: return "figure.step.training"
        case .generic: return "figure.run"
        }
    }

    var accent: Color {
        switch self {
        case .core: return .orange
        case .lunge: return .teal
        case .plank: return .indigo
        case .arms: return .pink
        case .obliques: return .purple
        case .innerThigh: return .mint
        case .glute: return .blue
        case .generic: return .gray
        }
    }
}

/// Which side of the body a unilateral movement trains.
enum Side: String, Codable, CaseIterable, Identifiable {
    case left
    case right
    case bilateral

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    var shortBadge: String? {
        switch self {
        case .left: return "L"
        case .right: return "R"
        case .bilateral: return nil
        }
    }
}

enum Difficulty: String, Codable, CaseIterable, Identifiable {
    case beginner
    case intermediate
    case advanced

    var id: String { rawValue }
    var displayName: String { rawValue.capitalized }

    var color: Color {
        switch self {
        case .beginner: return .green
        case .intermediate: return .orange
        case .advanced: return .red
        }
    }
}

// MARK: - Segment

/// One timed movement (or transition) inside a program.
struct Segment: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var durationSeconds: Int
    var spring: SpringSetting
    var focusArea: String
    var position: String
    var details: String
    var cues: [String]
    var corrections: [String]
    var variations: [String]
    var transitionNote: String?
    var side: Side
    var movementType: MovementType
    /// A pure transition/setup card (e.g. "Change springs") rather than a rep movement.
    var isTransition: Bool

    init(
        id: UUID = UUID(),
        title: String,
        durationSeconds: Int,
        spring: SpringSetting,
        focusArea: String = "",
        position: String = "",
        details: String = "",
        cues: [String] = [],
        corrections: [String] = [],
        variations: [String] = [],
        transitionNote: String? = nil,
        side: Side = .bilateral,
        movementType: MovementType = .generic,
        isTransition: Bool = false
    ) {
        self.id = id
        self.title = title
        self.durationSeconds = durationSeconds
        self.spring = spring
        self.focusArea = focusArea
        self.position = position
        self.details = details
        self.cues = cues
        self.corrections = corrections
        self.variations = variations
        self.transitionNote = transitionNote
        self.side = side
        self.movementType = movementType
        self.isTransition = isTransition
    }

    var durationLabel: String { Segment.timeString(durationSeconds) }

    static func timeString(_ seconds: Int) -> String {
        let m = seconds / 60
        let s = seconds % 60
        return String(format: "%d:%02d", m, s)
    }
}

// MARK: - Program

struct Program: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var subtitle: String
    var difficulty: Difficulty
    var focusAreas: [String]
    var segments: [Segment]
    var isBuiltIn: Bool

    init(
        id: UUID = UUID(),
        name: String,
        subtitle: String = "",
        difficulty: Difficulty = .intermediate,
        focusAreas: [String] = [],
        segments: [Segment] = [],
        isBuiltIn: Bool = false
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.difficulty = difficulty
        self.focusAreas = focusAreas
        self.segments = segments
        self.isBuiltIn = isBuiltIn
    }

    var totalDuration: Int { segments.reduce(0) { $0 + $1.durationSeconds } }

    var durationLabel: String {
        let minutes = Int((Double(totalDuration) / 60.0).rounded())
        return "\(minutes) min"
    }

    var preciseDurationLabel: String { Segment.timeString(totalDuration) }

    var movementCount: Int { segments.filter { !$0.isTransition }.count }

    /// Distinct spring configurations used across the program.
    var springsSummary: String {
        var seen: [String] = []
        for segment in segments where !segment.spring.springs.isEmpty {
            let s = segment.spring.summary
            if !seen.contains(s) { seen.append(s) }
        }
        return seen.isEmpty ? "—" : seen.joined(separator: ", ")
    }
}
