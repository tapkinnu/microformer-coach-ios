import SwiftUI

/// Shows the full segment list of a program with a prominent Start button.
struct ProgramDetailView: View {
    @EnvironmentObject var store: ProgramStore
    var program: Program

    @State private var startSession = false
    @State private var editing: Program?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                header

                ForEach(Array(program.segments.enumerated()), id: \.element.id) { idx, segment in
                    SegmentSummaryCard(order: idx + 1, segment: segment)
                }
            }
            .padding()
        }
        .navigationTitle(program.name)
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            Button {
                startSession = true
            } label: {
                Label("Start Class", systemImage: "play.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.accentColor)
                    .foregroundStyle(.black)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .padding()
            .background(.ultraThinMaterial)
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    if !program.isBuiltIn {
                        Button {
                            editing = program
                        } label: { Label("Edit Program", systemImage: "pencil") }
                    }
                    Button {
                        let copy = store.duplicateAsCustom(program)
                        editing = copy
                    } label: { Label("Duplicate to My Programs", systemImage: "doc.on.doc") }
                } label: { Image(systemName: "ellipsis.circle") }
            }
        }
        .fullScreenCover(isPresented: $startSession) {
            LiveSessionView(program: program)
        }
        .sheet(item: $editing) { program in
            ProgramEditorView(mode: .edit(program))
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            if !program.subtitle.isEmpty {
                Text(program.subtitle).foregroundStyle(.secondary)
            }
            HStack(spacing: 10) {
                Pill(text: program.difficulty.displayName, color: program.difficulty.color, filled: true)
                Pill(text: program.preciseDurationLabel, color: .accentColor)
                Pill(text: "\(program.movementCount) moves", color: .teal)
            }
            if !program.focusAreas.isEmpty {
                Text("Focus: " + program.focusAreas.joined(separator: ", "))
                    .font(.subheadline)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text("Springs used").font(.caption.bold()).foregroundStyle(.secondary)
                Text(program.springsSummary).font(.subheadline)
            }
        }
        .cardStyle()
    }
}

private struct SegmentSummaryCard: View {
    var order: Int
    var segment: Segment

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            ZStack {
                Circle().fill(segment.movementType.accent.opacity(0.25))
                Image(systemName: segment.movementType.systemImage)
                    .foregroundStyle(segment.movementType.accent)
            }
            .frame(width: 40, height: 40)

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("\(order). \(segment.title)")
                        .font(.headline)
                    if let badge = segment.side.shortBadge {
                        Pill(text: badge, color: .secondary)
                    }
                    Spacer()
                    Text(segment.durationLabel)
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
                if segment.isTransition {
                    Label("Transition / setup", systemImage: "arrow.left.arrow.right")
                        .font(.caption).foregroundStyle(.orange)
                }
                if !segment.focusArea.isEmpty {
                    Text(segment.focusArea).font(.caption).foregroundStyle(.secondary)
                }
                SpringChips(setting: segment.spring, compact: false)
                if !segment.details.isEmpty {
                    Text(segment.details).font(.subheadline).lineLimit(3)
                }
            }
        }
        .cardStyle()
    }
}
