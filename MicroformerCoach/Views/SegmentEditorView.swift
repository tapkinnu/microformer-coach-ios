import SwiftUI

/// Edits a single segment. Multi-line fields (cues/corrections/variations) are
/// captured one item per line and converted to arrays on save.
struct SegmentEditorView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var segment: Segment
    @State private var minutes: Int
    @State private var seconds: Int
    @State private var cuesText: String
    @State private var correctionsText: String
    @State private var variationsText: String

    var onSave: (Segment) -> Void

    static var blank: Segment {
        Segment(title: "", durationSeconds: 45,
                spring: .single(.black),
                movementType: .generic)
    }

    init(segment: Segment, onSave: @escaping (Segment) -> Void) {
        _segment = State(initialValue: segment)
        _minutes = State(initialValue: segment.durationSeconds / 60)
        _seconds = State(initialValue: segment.durationSeconds % 60)
        _cuesText = State(initialValue: segment.cues.joined(separator: "\n"))
        _correctionsText = State(initialValue: segment.corrections.joined(separator: "\n"))
        _variationsText = State(initialValue: segment.variations.joined(separator: "\n"))
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Movement") {
                    TextField("Title", text: $segment.title)
                    Picker("Type (animation)", selection: $segment.movementType) {
                        ForEach(MovementType.allCases) { type in
                            Label(type.displayName, systemImage: type.systemImage).tag(type)
                        }
                    }
                    Picker("Side", selection: $segment.side) {
                        ForEach(Side.allCases) { Text($0.displayName).tag($0) }
                    }
                    Toggle("Transition / setup card", isOn: $segment.isTransition)
                }

                Section("Duration") {
                    HStack {
                        Stepper("Minutes: \(minutes)", value: $minutes, in: 0...30)
                    }
                    HStack {
                        Stepper("Seconds: \(seconds)", value: $seconds, in: 0...59, step: 5)
                    }
                    Text("Total: \(Segment.timeString(minutes * 60 + seconds))")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section("Springs") {
                    ForEach($segment.spring.springs) { $spring in
                        HStack {
                            Picker("", selection: $spring.color) {
                                ForEach(SpringColor.allCases) { color in
                                    Text(color.displayName).tag(color)
                                }
                            }
                            .labelsHidden()
                            Spacer()
                            Stepper("×\(spring.count)", value: $spring.count, in: 1...4)
                                .fixedSize()
                        }
                    }
                    .onDelete { segment.spring.springs.remove(atOffsets: $0) }

                    Button {
                        segment.spring.springs.append(Spring(color: .white, count: 1))
                    } label: { Label("Add Spring", systemImage: "plus") }

                    TextField("Spring note (optional)",
                              text: Binding(
                                get: { segment.spring.note ?? "" },
                                set: { segment.spring.note = $0.isEmpty ? nil : $0 }))
                    Text("Preview: \(segment.spring.summary)")
                        .font(.caption).foregroundStyle(.secondary)
                }

                Section("Setup & Description") {
                    TextField("Focus / body area", text: $segment.focusArea)
                    TextField("Machine position / setup", text: $segment.position, axis: .vertical)
                    TextField("Description", text: $segment.details, axis: .vertical)
                }

                Section("Cues (one per line)") {
                    TextField("Cues", text: $cuesText, axis: .vertical).lineLimit(2...6)
                }
                Section("Corrections (one per line)") {
                    TextField("Corrections", text: $correctionsText, axis: .vertical).lineLimit(2...6)
                }
                Section("Variations (one per line)") {
                    TextField("Variations", text: $variationsText, axis: .vertical).lineLimit(2...6)
                }
                Section("Transition note") {
                    TextField("e.g. Change to 1 black spring", text: Binding(
                        get: { segment.transitionNote ?? "" },
                        set: { segment.transitionNote = $0.isEmpty ? nil : $0 }))
                }
            }
            .navigationTitle("Segment")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { save() }
                        .disabled(segment.title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }

    private func save() {
        segment.durationSeconds = max(minutes * 60 + seconds, 1)
        segment.cues = lines(cuesText)
        segment.corrections = lines(correctionsText)
        segment.variations = lines(variationsText)
        onSave(segment)
        dismiss()
    }

    private func lines(_ text: String) -> [String] {
        text.split(separator: "\n")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }
}
