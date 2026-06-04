import SwiftUI

/// Create or edit a custom program: metadata plus an editable, reorderable
/// list of segments. Saving persists through the shared store.
struct ProgramEditorView: View {
    enum Mode {
        case create
        case edit(Program)
    }

    @EnvironmentObject var store: ProgramStore
    @Environment(\.dismiss) private var dismiss

    @State private var program: Program
    @State private var focusAreasText: String
    @State private var editingSegment: Segment?
    @State private var addingSegment = false

    init(mode: Mode) {
        switch mode {
        case .create:
            let fresh = Program(name: "", subtitle: "", difficulty: .intermediate,
                                focusAreas: [], segments: [], isBuiltIn: false)
            _program = State(initialValue: fresh)
            _focusAreasText = State(initialValue: "")
        case .edit(let existing):
            _program = State(initialValue: existing)
            _focusAreasText = State(initialValue: existing.focusAreas.joined(separator: ", "))
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Class Info") {
                    TextField("Name", text: $program.name)
                    TextField("Subtitle / description", text: $program.subtitle, axis: .vertical)
                    Picker("Difficulty", selection: $program.difficulty) {
                        ForEach(Difficulty.allCases) { Text($0.displayName).tag($0) }
                    }
                    TextField("Focus areas (comma separated)", text: $focusAreasText)
                }

                Section {
                    HStack {
                        Label("\(program.preciseDurationLabel)", systemImage: "clock")
                        Spacer()
                        Label("\(program.movementCount) moves", systemImage: "figure.run")
                    }
                    .foregroundStyle(.secondary)
                    .font(.subheadline)
                } header: {
                    Text("Summary")
                }

                Section("Segments") {
                    ForEach(program.segments) { segment in
                        Button {
                            editingSegment = segment
                        } label: {
                            SegmentEditRow(segment: segment)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete { program.segments.remove(atOffsets: $0) }
                    .onMove { program.segments.move(fromOffsets: $0, toOffset: $1) }

                    Button {
                        addingSegment = true
                    } label: {
                        Label("Add Segment", systemImage: "plus.circle.fill")
                    }
                }
            }
            .navigationTitle(isNew ? "New Program" : "Edit Program")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") { save() }
                        .disabled(!isValid)
                }
                ToolbarItem(placement: .topBarTrailing) { EditButton() }
            }
            .sheet(isPresented: $addingSegment) {
                SegmentEditorView(segment: SegmentEditorView.blank) { newSegment in
                    program.segments.append(newSegment)
                }
            }
            .sheet(item: $editingSegment) { segment in
                SegmentEditorView(segment: segment) { updated in
                    if let idx = program.segments.firstIndex(where: { $0.id == updated.id }) {
                        program.segments[idx] = updated
                    }
                }
            }
        }
    }

    private var isNew: Bool {
        !store.customPrograms.contains { $0.id == program.id }
    }

    private var isValid: Bool {
        !program.name.trimmingCharacters(in: .whitespaces).isEmpty && !program.segments.isEmpty
    }

    private func save() {
        program.isBuiltIn = false
        program.focusAreas = focusAreasText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        store.addOrUpdate(program)
        dismiss()
    }
}

private struct SegmentEditRow: View {
    var segment: Segment

    var body: some View {
        HStack {
            Image(systemName: segment.movementType.systemImage)
                .foregroundStyle(segment.movementType.accent)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(segment.title.isEmpty ? "Untitled" : segment.title)
                    .font(.body.weight(.medium))
                Text("\(segment.durationLabel) · \(segment.spring.summary)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if let badge = segment.side.shortBadge {
                Pill(text: badge, color: .secondary)
            }
            Image(systemName: "chevron.right").font(.caption).foregroundStyle(.tertiary)
        }
    }
}
