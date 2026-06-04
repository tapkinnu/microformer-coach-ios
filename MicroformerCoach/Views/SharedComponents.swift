import SwiftUI

/// Small rounded pill used for spring chips, badges, difficulty, etc.
struct Pill: View {
    var text: String
    var color: Color = .secondary
    var filled: Bool = false

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(filled ? color.opacity(0.9) : color.opacity(0.18))
            .foregroundStyle(filled ? Color.black : color)
            .clipShape(Capsule())
    }
}

/// Renders a spring configuration as colored swatches plus a summary label.
struct SpringChips: View {
    var setting: SpringSetting
    var compact: Bool = false

    var body: some View {
        HStack(spacing: 6) {
            ForEach(expanded, id: \.self) { color in
                Circle()
                    .fill(color.swatch)
                    .frame(width: compact ? 12 : 16, height: compact ? 12 : 16)
                    .overlay(Circle().stroke(Color.white.opacity(0.35), lineWidth: 1))
            }
            if !compact {
                Text(setting.summary)
                    .font(.subheadline.weight(.semibold))
                if let note = setting.note, !note.isEmpty {
                    Text("· \(note)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private var expanded: [SpringColor] {
        setting.springs.flatMap { Array(repeating: $0.color, count: max($0.count, 1)) }
    }
}

/// Labeled block of bullet text (cues, corrections, variations).
struct BulletSection: View {
    var title: String
    var systemImage: String
    var tint: Color
    var items: [String]

    var body: some View {
        if !items.isEmpty {
            VStack(alignment: .leading, spacing: 6) {
                Label(title, systemImage: systemImage)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(tint)
                ForEach(items, id: \.self) { item in
                    HStack(alignment: .top, spacing: 8) {
                        Text("•").foregroundStyle(tint)
                        Text(item).font(.subheadline)
                    }
                }
            }
        }
    }
}

extension View {
    /// Card-style container used throughout the app.
    func cardStyle(_ background: Color = Color(.secondarySystemBackground)) -> some View {
        self
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}
