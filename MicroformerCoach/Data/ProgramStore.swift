import Foundation
import Combine
import SwiftUI

/// Single source of truth for built-in and user programs.
///
/// Built-in programs are decoded from the bundled `BuiltInPrograms.json`
/// resource. Custom programs are persisted to UserDefaults as JSON so they
/// survive relaunch with no external dependency.
final class ProgramStore: ObservableObject {
    @Published private(set) var builtInPrograms: [Program] = []
    @Published var customPrograms: [Program] = [] {
        didSet { persistCustom() }
    }

    private let customKey = "microformer.customPrograms.v1"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        loadBuiltIns()
        loadCustom()
    }

    var allPrograms: [Program] { builtInPrograms + customPrograms }

    // MARK: Loading

    private func loadBuiltIns() {
        guard let url = Bundle.main.url(forResource: "BuiltInPrograms", withExtension: "json") else {
            assertionFailure("BuiltInPrograms.json missing from bundle")
            return
        }
        do {
            let data = try Data(contentsOf: url)
            builtInPrograms = try JSONDecoder().decode([Program].self, from: data)
        } catch {
            assertionFailure("Failed to decode built-in programs: \(error)")
        }
    }

    private func loadCustom() {
        guard let data = defaults.data(forKey: customKey) else { return }
        if let decoded = try? JSONDecoder().decode([Program].self, from: data) {
            customPrograms = decoded
        }
    }

    private func persistCustom() {
        if let data = try? JSONEncoder().encode(customPrograms) {
            defaults.set(data, forKey: customKey)
        }
    }

    // MARK: Custom program CRUD

    func addOrUpdate(_ program: Program) {
        if let index = customPrograms.firstIndex(where: { $0.id == program.id }) {
            customPrograms[index] = program
        } else {
            customPrograms.append(program)
        }
    }

    func deleteCustom(at offsets: IndexSet) {
        customPrograms.remove(atOffsets: offsets)
    }

    func deleteCustom(_ program: Program) {
        customPrograms.removeAll { $0.id == program.id }
    }

    /// Copies a program (built-in or custom) into the editable custom list.
    func duplicateAsCustom(_ program: Program) -> Program {
        var copy = program
        copy.id = UUID()
        copy.name = program.name + " (Copy)"
        copy.isBuiltIn = false
        copy.segments = program.segments.map { segment in
            var s = segment
            s.id = UUID()
            return s
        }
        customPrograms.append(copy)
        return copy
    }
}
