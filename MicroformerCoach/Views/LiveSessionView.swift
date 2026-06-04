import SwiftUI

/// Full-screen live instructor mode. Large countdown, current + next movement,
/// progress, transport controls, and detail/transition cards.
struct LiveSessionView: View {
    @StateObject private var engine: SessionEngine
    @Environment(\.dismiss) private var dismiss

    init(program: Program) {
        _engine = StateObject(wrappedValue: SessionEngine(program: program))
    }

    var body: some View {
        ZStack {
            background.ignoresSafeArea()

            if engine.isFinished {
                finishedView
            } else {
                ScrollView {
                    VStack(spacing: 18) {
                        topBar
                        timerBlock
                        MovementAnimationView(
                            movementType: engine.current?.movementType ?? .generic,
                            side: engine.current?.side ?? .bilateral,
                            springTension: engine.current?.spring.totalTension ?? 0,
                            isActive: engine.isRunning
                        )
                        .frame(height: 150)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))

                        if let current = engine.current {
                            currentDetail(current)
                        }
                        if engine.springChangesNext, let next = engine.next {
                            springChangeCard(to: next)
                        }
                        nextPreview
                    }
                    .padding()
                    .padding(.bottom, 120)
                }
            }

            VStack {
                Spacer()
                if !engine.isFinished { transport }
            }
        }
        .onAppear { engine.start() }
    }

    // MARK: Sections

    private var background: some View {
        LinearGradient(
            colors: [
                (engine.current?.movementType.accent ?? .gray).opacity(0.35),
                Color.black
            ],
            startPoint: .top, endPoint: .bottom
        )
    }

    private var topBar: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.7))
            }
            Spacer()
            VStack(spacing: 2) {
                Text(engine.program.name).font(.subheadline.bold())
                Text("Move \(engine.index + 1) of \(engine.program.segments.count)")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            // Balance the layout with overall remaining time.
            VStack(alignment: .trailing, spacing: 2) {
                Text("Left").font(.caption2).foregroundStyle(.secondary)
                Text(Segment.timeString(engine.remainingOverall))
                    .font(.subheadline.monospacedDigit().bold())
            }
        }
    }

    private var timerBlock: some View {
        VStack(spacing: 10) {
            if let current = engine.current {
                HStack {
                    Image(systemName: current.movementType.systemImage)
                    Text(current.title)
                        .font(.title3.bold())
                        .multilineTextAlignment(.center)
                    if let badge = current.side.shortBadge {
                        Pill(text: badge, color: .white, filled: true)
                    }
                }
                .foregroundStyle(.white)

                Text(Segment.timeString(engine.remaining))
                    .font(.system(size: 86, weight: .heavy, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                    .animation(.snappy, value: engine.remaining)

                ProgressView(value: engine.segmentProgress)
                    .tint(.white)

                HStack {
                    SpringChips(setting: current.spring)
                        .foregroundStyle(.white)
                    Spacer()
                    if current.isTransition {
                        Pill(text: "Transition", color: .orange, filled: true)
                    }
                }

                // Whole-class progress.
                VStack(spacing: 4) {
                    ProgressView(value: engine.overallProgress)
                        .tint(.accentColor)
                    HStack {
                        Text("Class \(Int(engine.overallProgress * 100))%")
                        Spacer()
                        Text("\(Segment.timeString(engine.elapsedOverall)) / \(engine.program.preciseDurationLabel)")
                    }
                    .font(.caption2.monospacedDigit())
                    .foregroundStyle(.secondary)
                }
            }
        }
        .cardStyle(Color.white.opacity(0.08))
    }

    private func currentDetail(_ segment: Segment) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if !segment.position.isEmpty {
                Label(segment.position, systemImage: "figure.stand")
                    .font(.subheadline.weight(.semibold))
            }
            if !segment.details.isEmpty {
                Text(segment.details).font(.body)
            }
            BulletSection(title: "Cues", systemImage: "checkmark.circle",
                          tint: .green, items: segment.cues)
            BulletSection(title: "Corrections", systemImage: "exclamationmark.triangle",
                          tint: .orange, items: segment.corrections)
            BulletSection(title: "Variations", systemImage: "slider.horizontal.3",
                          tint: .cyan, items: segment.variations)
            if let note = segment.transitionNote, !note.isEmpty {
                Label(note, systemImage: "arrow.right.circle")
                    .font(.subheadline)
                    .foregroundStyle(.purple)
            }
        }
        .foregroundStyle(.white)
        .cardStyle(Color.white.opacity(0.06))
    }

    private func springChangeCard(to next: Segment) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Spring change coming up", systemImage: "arrow.left.arrow.right")
                .font(.headline)
                .foregroundStyle(.orange)
            HStack {
                VStack(alignment: .leading) {
                    Text("Now").font(.caption).foregroundStyle(.secondary)
                    SpringChips(setting: engine.current?.spring ?? .none)
                }
                Image(systemName: "arrow.right").foregroundStyle(.secondary)
                VStack(alignment: .leading) {
                    Text("Next").font(.caption).foregroundStyle(.secondary)
                    SpringChips(setting: next.spring)
                }
            }
        }
        .foregroundStyle(.white)
        .cardStyle(Color.orange.opacity(0.15))
    }

    private var nextPreview: some View {
        Group {
            if let next = engine.next {
                HStack(spacing: 12) {
                    Image(systemName: next.movementType.systemImage)
                        .foregroundStyle(next.movementType.accent)
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("UP NEXT").font(.caption2.bold()).foregroundStyle(.secondary)
                        Text(next.title).font(.headline)
                        Text("\(next.durationLabel) · \(next.spring.summary)")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if let badge = next.side.shortBadge {
                        Pill(text: badge, color: .secondary)
                    }
                }
                .foregroundStyle(.white)
                .cardStyle(Color.white.opacity(0.06))
            } else {
                Text("Last movement — finish strong!")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .cardStyle(Color.white.opacity(0.06))
            }
        }
    }

    private var transport: some View {
        HStack(spacing: 28) {
            controlButton("backward.fill") { engine.previous() }
            controlButton("gobackward") { engine.restart() }
            Button {
                engine.toggle()
            } label: {
                Image(systemName: engine.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(.black)
                    .frame(width: 78, height: 78)
                    .background(Circle().fill(Color.accentColor))
            }
            controlButton("forward.fill") { engine.next() }
        }
        .padding()
        .background(.ultraThinMaterial, in: Capsule())
        .padding(.bottom, 8)
    }

    private func controlButton(_ icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 54, height: 54)
                .background(Circle().fill(Color.white.opacity(0.15)))
        }
    }

    private var finishedView: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 80))
                .foregroundStyle(.green)
            Text("Class Complete").font(.largeTitle.bold()).foregroundStyle(.white)
            Text(engine.program.name).foregroundStyle(.secondary)
            Text("\(engine.program.preciseDurationLabel) · \(engine.program.movementCount) movements")
                .font(.subheadline).foregroundStyle(.secondary)
            HStack(spacing: 16) {
                Button {
                    engine.restart()
                } label: {
                    Label("Restart", systemImage: "gobackward")
                        .padding().background(Color.white.opacity(0.15))
                        .clipShape(Capsule()).foregroundStyle(.white)
                }
                Button {
                    dismiss()
                } label: {
                    Label("Done", systemImage: "checkmark")
                        .padding().background(Color.accentColor)
                        .clipShape(Capsule()).foregroundStyle(.black)
                }
            }
        }
        .padding()
    }
}
