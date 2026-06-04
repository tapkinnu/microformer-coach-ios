import SwiftUI

/// Entry screen: lists built-in and custom programs with summary metadata.
struct ProgramLibraryView: View {
    @EnvironmentObject var store: ProgramStore
    @State private var editingProgram: Program?
    @State private var showingNew = false

    var body: some View {
        NavigationStack {
            List {
                Section("Built-in Programs") {
                    ForEach(store.builtInPrograms) { program in
                        NavigationLink(value: program) {
                            ProgramRow(program: program)
                        }
                    }
                }

                Section("My Programs") {
                    if store.customPrograms.isEmpty {
                        Text("Tap + to build your own class.")
                            .foregroundStyle(.secondary)
                            .font(.subheadline)
                    }
                    ForEach(store.customPrograms) { program in
                        NavigationLink(value: program) {
                            ProgramRow(program: program)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                store.deleteCustom(program)
                            } label: { Label("Delete", systemImage: "trash") }
                            Button {
                                editingProgram = program
                            } label: { Label("Edit", systemImage: "pencil") }
                            .tint(.blue)
                        }
                    }
                    .onDelete { store.deleteCustom(at: $0) }
                }
            }
            .navigationTitle("Microformer Coach")
            .navigationDestination(for: Program.self) { program in
                ProgramDetailView(program: program)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNew = true
                    } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingNew) {
                ProgramEditorView(mode: .create)
            }
            .sheet(item: $editingProgram) { program in
                ProgramEditorView(mode: .edit(program))
            }
        }
    }
}

private struct ProgramRow: View {
    var program: Program

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(program.name)
                    .font(.headline)
                Spacer()
                Pill(text: program.difficulty.displayName, color: program.difficulty.color)
            }
            if !program.subtitle.isEmpty {
                Text(program.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            HStack(spacing: 12) {
                Label(program.durationLabel, systemImage: "clock")
                Label("\(program.movementCount) moves", systemImage: "figure.run")
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            if !program.focusAreas.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(program.focusAreas, id: \.self) { area in
                            Pill(text: area, color: .teal)
                        }
                    }
                }
            }
            Text("Springs: \(program.springsSummary)")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
